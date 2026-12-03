import 'package:flutter/foundation.dart';

class AppConfig {
  /// true  = fake in-app backend (works with no server).
  /// false = talk to your real API at [baseUrl].
  static const bool useMock = true;

  /// Android emulator reaches your PC at 10.0.2.2.
  /// Chrome / Windows / iOS simulator use localhost.
  /// Real phone: use your PC's LAN IP, e.g. http://192.168.1.5:8000
  static String get baseUrl {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000';
    }
    return 'http://localhost:8000';
  }
}
