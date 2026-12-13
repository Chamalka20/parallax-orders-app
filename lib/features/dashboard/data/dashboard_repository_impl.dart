import 'package:dio/dio.dart';
import 'package:parallax_orders/core/network/guarded_call.dart';
import '../domain/dashboard_repository.dart';
import '../domain/dashboard_stats.dart';
import '../domain/status_statistic.dart';

/// Dashboard repository backed by the REST API.
class DashboardRepositoryImpl implements DashboardRepository {
  DashboardRepositoryImpl(this._dio);

  final Dio _dio;

  /// Fetches the overall dashboard statistics.
  /// `guarded` wraps the call and converts errors into AppException.
  @override
  Future<DashboardStats> getStats() => guarded(() async {
        final res = await _dio.get('/dashboard/stats');
        return DashboardStats.fromJson(res.data as Map<String, dynamic>);
      });

  /// Fetches the order counts grouped by status.
  @override
  Future<List<StatusStatistic>> getStatusStats() => guarded(() async {
        final res = await _dio.get('/status-stats');
        // The list is nested under the "data" key of the response
        final list = (res.data as Map<String, dynamic>)['data'] as List;
        return list
            .map((e) => StatusStatistic.fromJson(e as Map<String, dynamic>))
            .toList();
      });
}
