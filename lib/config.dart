import 'package:flutter/foundation.dart';

class AppConfig {
  /// true  = fake in-app backend (works with no server).
  /// false = talk to your real API at [baseUrl].
  static const bool useMock = bool.fromEnvironment(
    'USE_MOCK',
    defaultValue: false,
  );

  /// OAuth 2.0 Web client ID from Google Cloud Console.
  static const String googleWebClientId = String.fromEnvironment(
    'GOOGLE_WEB_CLIENT_ID',
  );

  /// Android emulator reaches your PC at 10.0.2.2.
  /// Chrome / Windows / iOS simulator use localhost.
  /// Real phone: use your PC's LAN IP, e.g. http://192.168.1.5:8000
  /// Override at launch for a real phone / deployed server:
  ///   flutter run --dart-define=API_BASE_URL=http://192.168.1.5:8000
  static const String _baseUrlOverride = String.fromEnvironment('API_BASE_URL');

  static String get baseUrl {
    if (_baseUrlOverride.isNotEmpty) return _baseUrlOverride;
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000';
    }
    return 'http://localhost:8000';
  }
}
