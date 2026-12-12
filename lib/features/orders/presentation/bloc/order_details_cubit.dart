import '../../../../core/state/view_state.dart';
import '../../domain/order_details.dart';
import '../../domain/orders_repository.dart';

class OrderDetailsCubit extends LoadCubit<OrderDetails> {
  OrderDetailsCubit(this._repo, this.orderId);

  final OrdersRepository _repo;
  final String orderId;

  Future<void> load() => run(() => _repo.getOrderDetails(orderId));

  Future<void> addRemark(String text) async {
    final current = state;
    if (current is! ViewLoaded<OrderDetails>) return;
    final remark = await _repo.addRemark(orderId, text);
    if (!isClosed) emit(ViewLoaded(current.data.withRemark(remark)));
  }
}
