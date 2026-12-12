import '../../../../core/state/view_state.dart';
import '../../domain/dashboard_repository.dart';
import '../../domain/status_statistic.dart';

class StatusStatsCubit extends LoadCubit<List<StatusStatistic>> {
  StatusStatsCubit(this._repo);

  final DashboardRepository _repo;

  Future<void> load() => run(_repo.getStatusStats);
}
