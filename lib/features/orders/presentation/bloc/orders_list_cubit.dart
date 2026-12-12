import '../../../../core/state/view_state.dart';
import '../../domain/order_summary.dart';
import '../../domain/orders_repository.dart';

class OrdersListCubit extends LoadCubit<List<OrderSummary>> {
  OrdersListCubit(this._repo, {this.status});

  final OrdersRepository _repo;
  final String? status; // null = all orders

  Future<void> load() => run(() => _repo.getOrders(status: status));
}
