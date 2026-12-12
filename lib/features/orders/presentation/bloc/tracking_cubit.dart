import 'package:parallax_orders/features/orders/domain/order_tracking.dart';

import '../../../../core/state/view_state.dart';
import '../../domain/orders_repository.dart';

class TrackingCubit extends LoadCubit<TrackingInfo> {
  TrackingCubit(this._repo, this.orderId);

  final OrdersRepository _repo;
  final String orderId;

  Future<void> load() => run(() => _repo.getTracking(orderId));
}
