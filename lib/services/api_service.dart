import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config.dart';

class ApiException implements Exception {
  ApiException(this.message);
  final String message;
  @override
  String toString() => message;
}

class AuthResult {
  AuthResult(this.token, this.user);
  final String token;
  final Map<String, dynamic> user;
}

/// All server calls live here. Screens never call http directly.
///
/// Endpoints expected from your backend:
///   POST /api/auth/register  {name,email,password} -> {token,user}
///   POST /api/auth/login     {email,password}                   -> {token,user}
///   POST /api/auth/google    {id_token}                         -> {token,user}
///   POST /api/auth/forgot    {email}                            -> {message}
///   POST /api/auth/reset     {email,code,new_password}          -> {message}
///   POST /api/auth/logout    (Authorization: Bearer token)      -> {message}
class ApiService {
  // ---- mock storage (used when AppConfig.useMock == true) ----
  static final Map<String, Map<String, dynamic>> _mockUsers = {};
  static const mockResetCode = '123456';

  static void resetMock() => _mockUsers.clear();

  Future<AuthResult> register({
    required String name,
    required String email,
    required String password,
  }) async {
    if (AppConfig.useMock) {
      await _delay();
      final key = email.trim().toLowerCase();
      if (_mockUsers.containsKey(key)) {
        throw ApiException('This email is already registered');
      }
      _mockUsers[key] = {'name': name, 'email': key, 'password': password};
      return AuthResult('mock-token-$key', _publicUser(_mockUsers[key]!));
    }
    final data = await _post('/api/auth/register', {
      'name': name,
      'email': email.trim(),
      'password': password,
    });
    return _toResult(data);
  }

  Future<AuthResult> login(String email, String password) async {
    if (AppConfig.useMock) {
      await _delay();
      final u = _mockUsers[email.trim().toLowerCase()];
      if (u == null || u['password'] != password) {
        throw ApiException('Incorrect email or password');
      }
      return AuthResult('mock-token-${u['email']}', _publicUser(u));
    }
    final data = await _post('/api/auth/login', {
      'email': email.trim(),
      'password': password,
    });
    return _toResult(data);
  }

  Future<AuthResult> loginWithGoogle(String idToken) async {
    if (AppConfig.useMock) {
      throw ApiException(
        'Google sign-in requires the live backend. Set useMock=false.',
      );
    }
    final data = await _post('/api/auth/google', {'id_token': idToken});
    return _toResult(data);
  }

  Future<void> forgotPassword(String email) async {
    if (AppConfig.useMock) {
      await _delay();
      if (!_mockUsers.containsKey(email.trim().toLowerCase())) {
        throw ApiException('No account found with this email');
      }
      return;
    }
    await _post('/api/auth/forgot', {'email': email.trim()});
  }

  Future<void> resetPassword(
    String email,
    String code,
    String newPassword,
  ) async {
    if (AppConfig.useMock) {
      await _delay();
      final u = _mockUsers[email.trim().toLowerCase()];
      if (u == null) throw ApiException('No account found with this email');
      if (code.trim() != mockResetCode)
        throw ApiException('Invalid or expired code');
      u['password'] = newPassword;
      return;
    }
    await _post('/api/auth/reset', {
      'email': email.trim(),
      'code': code.trim(),
      'new_password': newPassword,
    });
  }

  Future<void> logout(String? token) async {
    if (AppConfig.useMock) return;
    try {
      await _post('/api/auth/logout', {}, token: token);
    } catch (_) {
      // Even if the server is unreachable we still clear the local session.
    }
  }

  // ---- helpers ----
  Future<void> _delay() => Future.delayed(const Duration(milliseconds: 600));

  Map<String, dynamic> _publicUser(Map<String, dynamic> u) => {
    'name': u['name'],
    'email': u['email'],
  };

  AuthResult _toResult(Map<String, dynamic> data) => AuthResult(
    data['token'] as String,
    Map<String, dynamic>.from(data['user'] as Map),
  );

  Future<Map<String, dynamic>> _post(
    String path,
    Map<String, dynamic> body, {
    String? token,
  }) async {
    http.Response res;
    try {
      res = await http
          .post(
            Uri.parse('${AppConfig.baseUrl}$path'),
            headers: {
              'Content-Type': 'application/json',
              if (token != null) 'Authorization': 'Bearer $token',
            },
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 15));
    } on TimeoutException {
      throw ApiException('Server took too long to respond');
    } catch (e) {
      throw ApiException(
        'Cannot reach the server at ${AppConfig.baseUrl}. Make sure the backend is running '
        '(uvicorn main:app --host 0.0.0.0 --port 8000) and the address is correct. ($e)',
      );
    }
    Map<String, dynamic> data = {};
    try {
      final decoded = jsonDecode(res.body);
      if (decoded is Map<String, dynamic>) data = decoded;
    } catch (_) {}
    if (res.statusCode >= 200 && res.statusCode < 300) return data;
    final detail = data['detail'] ?? data['message'];
    throw ApiException(
      detail is String ? detail : 'Something went wrong (${res.statusCode})',
    );
  }
}
