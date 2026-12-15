import 'package:agrisense/services/api_service.dart';
import 'package:flutter_test/flutter_test.dart';

// Runs against the built-in mock backend (AppConfig.useMock = true).
void main() {
  final api = ApiService();
  setUp(ApiService.resetMock);

  Future<void> reg() => api.register(
      name: 'Ali', email: 'ali@test.com', password: 'secret123');

  test('register then login works', () async {
    await reg();
    final r = await api.login('ali@test.com', 'secret123');
    expect(r.user['name'], 'Ali');
  });

  test('duplicate register fails', () async {
    await reg();
    expect(reg(), throwsA(isA<ApiException>()));
  });

  test('wrong password fails', () async {
    await reg();
    expect(api.login('ali@test.com', 'wrongpass1'), throwsA(isA<ApiException>()));
  });

  test('password reset works', () async {
    await reg();
    await api.forgotPassword('ali@test.com');
    await api.resetPassword('ali@test.com', ApiService.mockResetCode, 'newpass123');
    final r = await api.login('ali@test.com', 'newpass123');
    expect(r.token, isNotEmpty);
  });

  test('bad reset code fails', () async {
    await reg();
    expect(api.resetPassword('ali@test.com', '000000', 'newpass123'), throwsA(isA<ApiException>()));
  });
}
