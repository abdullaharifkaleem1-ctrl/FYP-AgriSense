import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show PlatformException;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../config.dart';

import 'api_service.dart';

/// Holds the current session (logged in / guest) and saves it on the device.
class AuthService extends ChangeNotifier {
  AuthService._();
  static final AuthService instance = AuthService._();

  final ApiService api = ApiService();
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: const ['email', 'profile'],
    serverClientId: AppConfig.googleWebClientId.isEmpty
        ? null
        : AppConfig.googleWebClientId,
  );
  SharedPreferences? _prefs;

  String? token;
  Map<String, dynamic>? user;
  bool isGuest = false;
  bool onboarded = false;
  String language = 'English';

  bool get isLoggedIn => token != null;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    token = _prefs!.getString('token');
    final u = _prefs!.getString('user');
    if (u != null) user = Map<String, dynamic>.from(jsonDecode(u) as Map);
    isGuest = _prefs!.getBool('guest') ?? false;
    onboarded = _prefs!.getBool('onboarded') ?? false;
    language = _prefs!.getString('lang') ?? 'English';
  }

  Future<void> _saveSession(AuthResult r) async {
    token = r.token;
    user = r.user;
    isGuest = false;
    await _prefs?.setString('token', r.token);
    await _prefs?.setString('user', jsonEncode(r.user));
    await _prefs?.setBool('guest', false);
    notifyListeners();
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final r = await api.register(name: name, email: email, password: password);
    await _saveSession(r);
  }

  Future<void> login(String email, String password) async =>
      _saveSession(await api.login(email, password));

  Future<void> loginWithGoogle() async {
    if (AppConfig.googleWebClientId.isEmpty) {
      throw ApiException(
        'Google sign-in is not configured. Run the app with '
        '--dart-define=GOOGLE_WEB_CLIENT_ID=YOUR_WEB_CLIENT_ID',
      );
    }
    if (kIsWeb ||
        (defaultTargetPlatform != TargetPlatform.android &&
            defaultTargetPlatform != TargetPlatform.iOS)) {
      throw ApiException(
        'Google sign-in works on Android and iOS only. Use email sign-up on this platform.',
      );
    }
    GoogleSignInAccount? account;
    String? idToken;
    try {
      account = await _googleSignIn.signIn();
      if (account == null) throw ApiException('Google sign-in was cancelled.');
      idToken = (await account.authentication).idToken;
    } on ApiException {
      rethrow;
    } on PlatformException catch (e) {
      await _googleSignIn.signOut().catchError((_) => null);
      final code = '${e.code} ${e.message}';
      if (code.contains('10') || code.contains('sign_in_failed')) {
        throw ApiException(
          'Google sign-in failed (OAuth setup). Check that the Android OAuth client in Google Cloud '
          'matches your package name and SHA-1 fingerprint. ($code)',
        );
      }
      if (code.contains('network_error')) {
        throw ApiException('Network error while contacting Google.');
      }
      throw ApiException('Google sign-in failed: $code');
    }
    if (idToken == null || idToken.isEmpty) {
      await _googleSignIn.signOut().catchError((_) => null);
      throw ApiException(
        'Google did not return an ID token. Check GOOGLE_WEB_CLIENT_ID is the Web client ID.',
      );
    }
    try {
      await _saveSession(await api.loginWithGoogle(idToken));
    } catch (_) {
      await _googleSignIn.signOut().catchError((_) => null);
      rethrow;
    }
  }

  /// Guest / demo mode: no server call, sample data only.
  Future<void> startGuest() async {
    token = null;
    user = {'name': 'Guest', 'email': ''};
    isGuest = true;
    await _prefs?.remove('token');
    await _prefs?.setBool('guest', true);
    notifyListeners();
  }

  Future<void> logout() async {
    final t = token;
    try {
      await _googleSignIn.signOut();
    } catch (_) {} // ignore: no Google session
    token = null;
    user = null;
    isGuest = false;
    await _prefs?.remove('token');
    await _prefs?.remove('user');
    await _prefs?.setBool('guest', false);
    notifyListeners();
    if (t != null) await api.logout(t);
  }

  Future<void> setOnboarded() async {
    onboarded = true;
    await _prefs?.setBool('onboarded', true);
  }

  Future<void> setLanguage(String l) async {
    language = l;
    await _prefs?.setString('lang', l);
    notifyListeners();
  }
}
