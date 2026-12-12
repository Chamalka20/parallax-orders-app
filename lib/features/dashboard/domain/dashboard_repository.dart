import 'dashboard_stats.dart';
import 'status_statistic.dart';

abstract class DashboardRepository {
  Future<DashboardStats> getStats();
  Future<List<StatusStatistic>> getStatusStats();
}
