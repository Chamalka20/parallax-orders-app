import '../../../../core/state/view_state.dart';
import '../../domain/order_details.dart';
import '../../domain/orders_repository.dart';

class OrderDetailsCubit extends LoadCubit<OrderDetails> {
  OrderDetailsCubit(this._repo, this.orderId);

  final OrdersRepository _repo;
  final String orderId;

  Future<void> load() => run(() => _repo.getOrderDetails(orderId));
}
