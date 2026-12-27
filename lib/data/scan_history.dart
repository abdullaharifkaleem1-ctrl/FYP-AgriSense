import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart' show XFile;
import 'package:shared_preferences/shared_preferences.dart';

import '../services/auth_service.dart';
import '../services/freshness_classifier.dart';

/// One saved scan.
class ScanRecord {
  ScanRecord({
    required this.id,
    required this.name,
    required this.label,
    required this.confidence,
    required this.time,
    this.thumb,
  });

  final String id;

  /// Fruit or vegetable name; null when the AI was not sure.
  final String? name;

  /// 'Fresh', 'Semi-fresh' or 'Rotten'.
  final String label;
  final int confidence; // %
  final DateTime time;

  /// Small JPEG copy of the photo (the camera file is only temporary).
  final Uint8List? thumb;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'label': label,
    'confidence': confidence,
    'time': time.millisecondsSinceEpoch,
    'thumb': thumb == null ? null : base64Encode(thumb!),
  };

  factory ScanRecord.fromJson(Map<String, dynamic> j) => ScanRecord(
    id: j['id'] as String,
    name: j['name'] as String?,
    label: j['label'] as String,
    confidence: j['confidence'] as int,
    time: DateTime.fromMillisecondsSinceEpoch(j['time'] as int),
    thumb: j['thumb'] == null ? null : base64Decode(j['thumb'] as String),
  );
}

/// Shrinks a photo to at most 240 px. Returns null if it cannot be read.
Uint8List? _thumbnail(Uint8List bytes) {
  final decoded = img.decodeImage(bytes);
  if (decoded == null) return null;
  final upright = img.bakeOrientation(decoded);
  final wide = upright.width >= upright.height;
  final small = img.copyResize(
    upright,
    width: wide ? 240 : null,
    height: wide ? null : 240,
  );
  return img.encodeJpg(small, quality: 78);
}

/// Scan history saved on the device, kept separately for each account.
class ScanHistory extends ChangeNotifier {
  ScanHistory._() {
    AuthService.instance.addListener(load);
  }
  static final ScanHistory instance = ScanHistory._();

  /// Oldest scans are dropped past this, so storage stays small.
  static const maxItems = 100;

  List<ScanRecord> _items = [];
  String? _loadedKey;
  Future<void> _queue = Future.value();

  List<ScanRecord> get items => List.unmodifiable(_items);
  int get count => _items.length;

  String get _key {
    final email = (AuthService.instance.user?['email'] as String?) ?? '';
    return 'scan_history_v1:${email.isEmpty ? 'guest' : email.toLowerCase()}';
  }

  /// Changes run one at a time, so a slow save never overwrites a delete.
  Future<void> _run(Future<void> Function() job) =>
      _queue = _queue.then((_) => job()).catchError((Object e) {
        debugPrint('Scan history error: $e');
      });

  Future<List<ScanRecord>> _read(String key) async {
    final prefs = await SharedPreferences.getInstance();
    final list = <ScanRecord>[];
    for (final s in prefs.getStringList(key) ?? const <String>[]) {
      try {
        list.add(ScanRecord.fromJson(jsonDecode(s) as Map<String, dynamic>));
      } catch (_) {
        // Skip a damaged entry instead of losing the whole history.
      }
    }
    return list;
  }

  Future<void> _write(String key, List<ScanRecord> list) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(key, [
      for (final r in list) jsonEncode(r.toJson()),
    ]);
    if (key == _key) {
      _items = list;
      _loadedKey = key;
      notifyListeners();
    }
  }

  /// Loads the current account's history (does nothing if already loaded).
  Future<void> load() => _run(() async {
    final key = _key;
    if (key == _loadedKey) return;
    _items = await _read(key);
    _loadedKey = key;
    notifyListeners();
  });

  /// Saves a finished scan, newest first.
  Future<void> add(FreshnessResult r, String photoPath) {
    final key = _key;
    final time = DateTime.now();
    final bytes = XFile(photoPath).readAsBytes()..ignore();
    return _run(() async {
      Uint8List? thumb;
      try {
        thumb = await compute(_thumbnail, await bytes);
      } catch (e) {
        debugPrint('Thumbnail failed: $e');
      }
      // Same rule as the result card: below 50% the name is not shown.
      final sure = (r.produce[r.produceLabel] ?? 0) >= 50;
      final record = ScanRecord(
        id: '${time.microsecondsSinceEpoch}',
        name: sure ? r.produceLabel : null,
        label: r.label,
        confidence: (r.confidence[r.label] ?? 0).round(),
        time: time,
        thumb: thumb,
      );
      final list = [record, ...await _read(key)];
      await _write(key, list.take(maxItems).toList());
    });
  }

  Future<void> remove(String id) {
    final key = _key;
    return _run(() async {
      final list = await _read(key);
      list.removeWhere((r) => r.id == id);
      await _write(key, list);
    });
  }

  Future<void> clear() {
    final key = _key;
    return _run(() => _write(key, []));
  }
}
