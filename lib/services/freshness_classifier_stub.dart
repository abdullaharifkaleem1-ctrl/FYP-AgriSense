import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config.dart';
import 'not_produce.dart';

class FreshnessResult {
  FreshnessResult(
    this.label,
    this.confidence, {
    this.produceLabel,
    this.produce = const {},
    this.produceError,
  });
  final String? produceError;
  final String label;
  final String? produceLabel;
  final Map<String, double> produce;
  final Map<String, double> confidence;
}

/// Web version: sends the photo to the backend, which runs the same model.
class FreshnessClassifier {
  Future<void> load() async {}

  Future<FreshnessResult> classify(String path) async {
    // On web, the picked image path is a blob: URL the browser can fetch.
    final bytes = (await http.get(Uri.parse(path))).bodyBytes;
    final req =
        http.MultipartRequest(
            'POST',
            Uri.parse('${AppConfig.baseUrl}/api/scan/freshness'),
          )
          ..files.add(
            http.MultipartFile.fromBytes('file', bytes, filename: 'photo.jpg'),
          );
    final res = await http.Response.fromStream(
      await req.send().timeout(const Duration(seconds: 60)),
    );
    if (res.statusCode == 422 && res.body.contains('blurry_photo')) {
      throw BlurryPhotoException();
    }
    if (res.statusCode == 422 && res.body.contains('not_produce')) {
      throw NotProduceException();
    }
    if (res.statusCode != 200) {
      throw Exception(
        'Scan server error (${res.statusCode}). Is the backend running?',
      );
    }
    final j = jsonDecode(res.body) as Map<String, dynamic>;
    Map<String, double> percents(Object? m) => (m as Map<String, dynamic>).map(
      (k, v) => MapEntry(k, (v as num).toDouble()),
    );
    final produce = j['produce'] as Map<String, dynamic>?;
    return FreshnessResult(
      j['label'] as String,
      percents(j['confidence']),
      produceLabel: produce?['label'] as String?,
      produce: produce == null ? const {} : percents(produce['confidence']),
      produceError: produce == null
          ? (j['produce_error'] as String? ??
                'The server sent no item name. Redeploy the backend.')
          : null,
    );
  }

  void dispose() {}
}
