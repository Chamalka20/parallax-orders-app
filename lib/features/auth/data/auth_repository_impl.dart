import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../../core/errors/app_exception.dart';
import '../domain/auth_repository.dart';
import '../domain/auth_session.dart';

class AuthRepositoryImpl implements AuthRepository {
  static const _tokenKey = 'auth_token';

  final Dio _dio;
  final FlutterSecureStorage _storage;

  AuthRepositoryImpl(this._dio, this._storage);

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

      final data = res.data as Map<String, dynamic>;
      final user = data['user'] as Map<String, dynamic>;
      final session = AuthSession(
        token: data['token'] as String,
        name: user['name'] as String,
        email: user['email'] as String,
      );
      if (rememberMe) {
        await _storage.write(key: _tokenKey, value: session.token);
      }
      return session;
    } on DioException catch (e) {
      if (e.error is AppException) throw e.error as AppException;
      throw const AppException('Something went wrong.');
    } on TypeError {
      throw const AppException('Unexpected response from server.');
    }
  }

  @override
  Future<void> forgotPassword(String email) async {
    try {
      await _dio.post('/auth/forgot-password', data: {'email': email});
    } on DioException catch (e) {
      if (e.error is AppException) throw e.error as AppException;
      throw const AppException('Something went wrong.');
    }
  }

  @override
  Future<String?> savedToken() => _storage.read(key: _tokenKey);

  @override
  Future<void> logout() => _storage.delete(key: _tokenKey);
}
