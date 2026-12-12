import 'package:parallax_orders/features/orders/domain/order_tracking.dart';

import 'order_details.dart';
import 'order_summary.dart';

abstract class OrdersRepository {
  Future<List<OrderCount>> getSummary();

  /// [status] null = all orders.
  Future<List<OrderSummary>> getOrders({String? status});

  Future<OrderDetails> getOrderDetails(String id);

  Future<RemarkEntry> addRemark(String orderId, String remark);

  Future<TrackingInfo> getTracking(String orderId);
}
