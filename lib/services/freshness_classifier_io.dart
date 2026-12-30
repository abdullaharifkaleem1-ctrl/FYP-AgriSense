import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter/services.dart' show rootBundle;
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

import 'not_produce.dart';

class FreshnessResult {
  FreshnessResult(
    this.label,
    this.confidence, {
    this.produceLabel,
    this.produce = const {},
    this.produceError,
  });
  final String label;

  /// Why the item could not be identified (null when it worked).
  final String? produceError;

  /// What the produce model thinks the item is (null if that model failed),
  /// and the percent for every class it knows.
  final String? produceLabel;
  final Map<String, double> produce;

  /// Percent per class, e.g. {'Fresh': 5.2, 'Semi-fresh': 20.1, 'Rotten': 74.7}
  final Map<String, double> confidence;
}

const _size = 224;

/// Decodes, rotates, resizes and normalises the photo. Runs on a background
/// isolate so the UI (spinner, animations) never freezes while it works.
/// MobileNetV2 input: pixels scaled to [-1, 1], shape [224, 224, 3] flattened.
Float32List _prepare(String path) {
  final decoded = img.decodeImage(File(path).readAsBytesSync());
  if (decoded == null) throw Exception('Could not read this image');
  final oriented = img.bakeOrientation(decoded);
  final resized = img.copyResize(oriented, width: _size, height: _size);
  _checkPhoto(resized);
  _checkSharpness(resized);
  final out = Float32List(_size * _size * 3);
  var i = 0;
  for (var y = 0; y < _size; y++) {
    for (var x = 0; x < _size; x++) {
      final p = resized.getPixel(x, y);
      out[i++] = p.r / 127.5 - 1.0;
      out[i++] = p.g / 127.5 - 1.0;
      out[i++] = p.b / 127.5 - 1.0;
    }
  }
  return out;
}

/// Rejects photos that are almost black or one flat colour. The models always
/// pick one of their classes, even for these. Same limits as backend/main.py.
void _checkPhoto(img.Image im) {
  var lit = 0;
  var sum = 0.0;
  var sumSq = 0.0;
  for (final p in im) {
    if (p.r > 60 || p.g > 60 || p.b > 60) lit++;
    final l = 0.299 * p.r + 0.587 * p.g + 0.114 * p.b;
    sum += l;
    sumSq += l * l;
  }
  final n = im.width * im.height;
  final mean = sum / n;
  final variance = sumSq / n - mean * mean;
  if (lit / n < 0.10 || variance < 100) throw NotProduceException();
}

/// Rejects blurred photos. A sharp photo has strong differences between
/// neighbouring pixels; blur smooths them out. The score is the variance of
/// the Laplacian of the grey image.
void _checkSharpness(img.Image im) {
  final w = im.width;
  final h = im.height;
  final grey = Float64List(w * h);
  for (final p in im) {
    grey[p.y * w + p.x] = 0.299 * p.r + 0.587 * p.g + 0.114 * p.b;
  }
  var sum = 0.0;
  var sumSq = 0.0;
  for (var y = 1; y < h - 1; y++) {
    for (var x = 1; x < w - 1; x++) {
      final i = y * w + x;
      final edge =
          4 * grey[i] - grey[i - 1] - grey[i + 1] - grey[i - w] - grey[i + w];
      sum += edge;
      sumSq += edge * edge;
    }
  }
  final n = (w - 2) * (h - 2);
  final mean = sum / n;
  if (sumSq / n - mean * mean < minSharpness) throw BlurryPhotoException();
}

/// Runs the AgriSense freshness model on the phone (no server needed).
// SPRINT2-9: tells the freshness of the produce.
class FreshnessClassifier {
  static const _modelAsset = 'assets/agrisense_freshness.tflite';
  static const _labels = ['Fresh', 'Semi-fresh', 'Rotten'];

  // Extra weight for 'Rotten'. Off since the model was retrained.
  static const _rottenBoost = 1.0;

  // Produce identification model (5 classes). Class names, one per line, in
  // the same order as the model's outputs, live in the labels file.
  static const _produceAsset = 'assets/agrisense_produce.tflite';
  static const _produceLabelsAsset = 'assets/agrisense_produce_labels.txt';

  // Minimum percent the top produce class needs before we show any result.
  // Starting value, tune it with real photos (see backend/main.py).
  static const _minProduceConfidence = 50.0;
  // Minimum gap (percentage points) between the top two classes.
  static const _minProduceMargin = 20.0;

  Interpreter? _interpreter;
  Interpreter? _produceInterpreter;
  List<String> _produceLabels = const [];
  String? _produceError;

  Future<void> load() async {
    _interpreter ??= await Interpreter.fromAsset(_modelAsset);
  }

  Future<void> _loadProduce() async {
    if (_produceInterpreter != null) return;
    final raw = await rootBundle.loadString(_produceLabelsAsset);
    _produceLabels = raw
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();
    _produceInterpreter = await Interpreter.fromAsset(_produceAsset);
  }

  /// Returns percent per class, or null if the produce model is unavailable.
  /// A failure here never blocks the freshness result.
  Map<String, double>? _identify(List input) {
    try {
      final it = _produceInterpreter;
      if (it == null) return null;
      final n = it.getOutputTensor(0).shape.last;
      final out = [List<double>.filled(n, 0.0)];
      it.run(input, out);
      return {
        for (var i = 0; i < n; i++)
          (i < _produceLabels.length ? _produceLabels[i] : 'Class ${i + 1}'):
              out[0][i] * 100,
      };
    } catch (e) {
      _produceError = '$e';
      debugPrint('Produce model failed: $e');
      return null;
    }
  }

  Future<FreshnessResult> classify(String path) async {
    // Load the model and prepare the image at the same time.
    final results = await Future.wait([
      load(),
      _loadProduce().catchError((Object e) {
        _produceError = '$e';
        debugPrint('Produce model failed to load: $e');
      }),
      Isolate.run(() => _prepare(path)),
    ]);
    final data = results[2] as Float32List;

    final input = [
      List.generate(
        _size,
        (y) => List.generate(_size, (x) {
          final o = (y * _size + x) * 3;
          return [data[o], data[o + 1], data[o + 2]];
        }),
      ),
    ];
    final output = [List<double>.filled(3, 0.0)];

    _interpreter!.run(input, output);

    final probs = List<double>.from(output[0]);
    probs[2] *= _rottenBoost;
    final total = probs.reduce((a, b) => a + b);

    var best = 0;
    for (var i = 1; i < 3; i++) {
      if (probs[i] > probs[best]) best = i;
    }

    final percent = {
      for (var i = 0; i < 3; i++) _labels[i]: probs[i] / total * 100,
    };

    // Both models use the same 224x224 [-1, 1] input.
    final ident = _identify(input);
    String? topProduce;
    if (ident != null) {
      final top = ident.entries.reduce((a, b) => a.value >= b.value ? a : b);
      final scores = ident.values.toList()..sort((a, b) => b.compareTo(a));
      final margin = scores[0] - scores[1];
      // Reject when the model says "not produce", is not confident enough,
      // or cannot choose between two classes. Otherwise random photos get a
      // random name and a freshness score.
      if (isNotProduceLabel(top.key) ||
          top.value < _minProduceConfidence ||
          margin < _minProduceMargin) {
        throw NotProduceException();
      }
      topProduce = top.key;
      ident.removeWhere((name, _) => isNotProduceLabel(name));
    }
    return FreshnessResult(
      _labels[best],
      percent,
      produceLabel: topProduce,
      produce: ident ?? const {},
      produceError: ident == null
          ? (_produceError ?? 'Produce model unavailable')
          : null,
    );
  }

  void dispose() {
    _interpreter?.close();
    _interpreter = null;
    _produceInterpreter?.close();
    _produceInterpreter = null;
  }
}
