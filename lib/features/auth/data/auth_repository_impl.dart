import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../../core/errors/app_exception.dart';
import '../domain/auth_repository.dart';
import '../domain/auth_session.dart';

/// Auth repository backed by the REST API and secure token storage.
class AuthRepositoryImpl implements AuthRepository {
  /// Storage key for the saved auth token.
  static const _tokenKey = 'auth_token';

  final Dio _dio;
  final FlutterSecureStorage _storage;

  AuthRepositoryImpl(this._dio, this._storage);

  /// Logs in and returns the session. Saves the token only if [rememberMe] is true.
  @override
  Future<AuthSession> login({
    required String email,
    required String password,
    required bool rememberMe,
  }) async {
    try {
      final res = await _dio.post('/auth/login', data: {
        'email': email,
        'password': password,
      });

      // Parse the server response into a session
      final data = res.data as Map<String, dynamic>;
      final user = data['user'] as Map<String, dynamic>;
      final session = AuthSession(
        token: data['token'] as String,
        name: user['name'] as String,
        email: user['email'] as String,
      );

      // Persist the token so the user stays logged in
      if (rememberMe) {
        await _storage.write(key: _tokenKey, value: session.token);
      }
      return session;
    } on DioException catch (e) {
      // Rethrow the friendly error set by the Dio interceptor
      if (e.error is AppException) throw e.error as AppException;
      throw const AppException('Something went wrong.');
    } on TypeError {
      // Response had missing or wrongly typed fields
      throw const AppException('Unexpected response from server.');
    }
  }

  /// Requests a password reset for [email].
  @override
  Future<void> forgotPassword(String email) async {
    try {
      await _dio.post('/auth/forgot-password', data: {'email': email});
    } on DioException catch (e) {
      if (e.error is AppException) throw e.error as AppException;
      throw const AppException('Something went wrong.');
    }
  }

  /// Returns the saved token, or null if none.
  @override
  Future<String?> savedToken() => _storage.read(key: _tokenKey);

  /// Logs out by deleting the saved token.
  @override
  Future<void> logout() => _storage.delete(key: _tokenKey);
}
