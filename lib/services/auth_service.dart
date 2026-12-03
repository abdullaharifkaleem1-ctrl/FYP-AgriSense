import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'api_service.dart';

/// Holds the current session (logged in / guest) and saves it on the device.
class AuthService extends ChangeNotifier {
  AuthService._();
  static final AuthService instance = AuthService._();

  final ApiService api = ApiService();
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
    final r = await api.register(
        name: name, email: email, password: password);
    await _saveSession(r);
  }

  Future<void> login(String email, String password) async =>
      _saveSession(await api.login(email, password));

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
