import 'package:dio/dio.dart';
import 'package:parallax_orders/core/network/guarded_call.dart';
import '../domain/dashboard_repository.dart';
import '../domain/dashboard_stats.dart';
import '../domain/status_statistic.dart';

class DashboardRepositoryImpl implements DashboardRepository {
  DashboardRepositoryImpl(this._dio);

  final Dio _dio;

  @override
  Future<DashboardStats> getStats() => guarded(() async {
        final res = await _dio.get('/dashboard/stats');
        return DashboardStats.fromJson(res.data as Map<String, dynamic>);
      });

  @override
  Future<List<StatusStatistic>> getStatusStats() => guarded(() async {
        final res = await _dio.get('/status-stats');
        final list = (res.data as Map<String, dynamic>)['data'] as List;
        return list
            .map((e) => StatusStatistic.fromJson(e as Map<String, dynamic>))
            .toList();
      });
}
