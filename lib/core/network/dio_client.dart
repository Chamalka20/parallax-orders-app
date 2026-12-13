import 'package:dio/dio.dart';
import '../config/app_config.dart';
import '../errors/app_exception.dart';

/// Reads the current auth token (null if the user is logged out).
typedef TokenReader = Future<String?> Function();

/// Creates the shared Dio client used for all API calls.
Dio createDio(TokenReader readToken) {
  final dio = Dio(BaseOptions(
    baseUrl: AppConfig.baseUrl,
    connectTimeout: const Duration(seconds: 15),
    receiveTimeout: const Duration(seconds: 15),
    headers: {'Content-Type': 'application/json'},
  ));

  dio.interceptors.add(InterceptorsWrapper(
    // Attach the Bearer token to every request, if one exists
    onRequest: (options, handler) async {
      final token = await readToken();
      if (token != null) options.headers['Authorization'] = 'Bearer $token';
      handler.next(options);
    },
    // Convert Dio errors into user-friendly AppException messages
    onError: (e, handler) {
      handler.reject(DioException(
        requestOptions: e.requestOptions,
        response: e.response,
        type: e.type,
        error: _mapError(e),
      ));
    },
  ));
  return dio;
}

/// Maps a DioException to a readable AppException message.
AppException _mapError(DioException e) {
  switch (e.type) {
    // Any timeout
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.receiveTimeout:
    case DioExceptionType.sendTimeout:
      return const AppException('Request timed out. Please try again.');

    // Device is offline or server unreachable
    case DioExceptionType.connectionError:
      return const AppException('No internet connection.');

    default:
      final code = e.response?.statusCode;

      // 401 is treated as a failed login
      if (code == 401) return const AppException('Invalid email or password.');

      // Use the server's "message" field if present, else a generic message
      final msg = e.response?.data is Map ? e.response?.data['message'] : null;
      return AppException(msg?.toString() ?? 'Something went wrong.');
  }
}
