import '../../../../core/state/view_state.dart';
import '../../domain/dashboard_repository.dart';
import '../../domain/dashboard_stats.dart';

class DashboardCubit extends LoadCubit<DashboardStats> {
  DashboardCubit(this._repo);

  final DashboardRepository _repo;

  Future<void> load() => run(_repo.getStats);
}
