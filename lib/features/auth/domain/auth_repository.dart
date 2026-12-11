import 'auth_session.dart';

abstract class AuthRepository {
  Future<AuthSession> login({
    required String email,
    required String password,
    required bool rememberMe,
  });

  Future<String?> savedToken();

  Future<void> logout();
}
