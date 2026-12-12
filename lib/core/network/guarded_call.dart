import 'package:dio/dio.dart';
import 'package:parallax_orders/core/errors/app_exception.dart';

/// Runs an API call and converts every failure into an [AppException],
/// so repositories don't repeat the same try/catch (same rules as login).
Future<T> guarded<T>(Future<T> Function() call) async {
  try {
    return await call();
  } on DioException catch (e) {
    if (e.error is AppException) throw e.error as AppException;
    throw const AppException('Something went wrong.');
  } on TypeError {
    throw const AppException('Unexpected response from server.');
  }
}
