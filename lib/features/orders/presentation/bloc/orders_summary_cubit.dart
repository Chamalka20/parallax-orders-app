import '../../../../core/state/view_state.dart';
import '../../domain/order_summary.dart';
import '../../domain/orders_repository.dart';

class OrdersSummaryCubit extends LoadCubit<List<OrderCount>> {
  OrdersSummaryCubit(this._repo);

  final OrdersRepository _repo;

  Future<void> load() => run(_repo.getSummary);
}
