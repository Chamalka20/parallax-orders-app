import 'package:dio/dio.dart';
import '../config/app_config.dart';
import '../errors/app_exception.dart';

typedef TokenReader = Future<String?> Function();

Dio createDio(TokenReader readToken) {
  final dio = Dio(BaseOptions(
    baseUrl: AppConfig.baseUrl,
    connectTimeout: const Duration(seconds: 15),
    receiveTimeout: const Duration(seconds: 15),
    headers: {'Content-Type': 'application/json'},
  ));

  dio.interceptors.add(InterceptorsWrapper(
    onRequest: (options, handler) async {
      final token = await readToken();
      if (token != null) options.headers['Authorization'] = 'Bearer $token';
      handler.next(options);
    },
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

AppException _mapError(DioException e) {
  switch (e.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.receiveTimeout:
    case DioExceptionType.sendTimeout:
      return const AppException('Request timed out. Please try again.');
    case DioExceptionType.connectionError:
      return const AppException('No internet connection.');
    default:
      final code = e.response?.statusCode;
      if (code == 401) return const AppException('Invalid email or password.');
      final msg = e.response?.data is Map ? e.response?.data['message'] : null;
      return AppException(msg?.toString() ?? 'Something went wrong.');
  }
}
