import 'package:dio/dio.dart';
import 'package:parallax_orders/core/utils/formatters.dart';
import 'package:parallax_orders/features/orders/domain/order_tracking.dart';

import '../../../core/network/guarded_call.dart';
import '../domain/order_details.dart';
import '../domain/order_summary.dart';
import '../domain/orders_repository.dart';

/// Orders repository backed by the REST API.
class OrdersRepositoryImpl implements OrdersRepository {
  OrdersRepositoryImpl(this._dio);

  final Dio _dio;

  /// Extracts the list stored under the "data" key of a response body.
  List<Map<String, dynamic>> _rows(Object? body) =>
      ((body as Map<String, dynamic>)['data'] as List)
          .cast<Map<String, dynamic>>();

  /// Fetches order counts for the summary screen.
  @override
  Future<List<OrderCount>> getSummary() => guarded(() async {
        final res = await _dio.get('/orders/summary');
        return _rows(res.data).map(OrderCount.fromJson).toList();
      });

  /// Fetches the orders list. Filters by [status] only when it is provided.
  @override
  Future<List<OrderSummary>> getOrders({String? status}) => guarded(() async {
        final res = await _dio.get('/orders',
            queryParameters: {if (status != null) 'status': status});
        return _rows(res.data).map(OrderSummary.fromJson).toList();
      });

  /// Fetches an order's details and its remarks together.
  @override
  Future<OrderDetails> getOrderDetails(String id) => guarded(() async {
        // Both requests run at the same time.
        final (details, remarks) = await (
          _dio.get('/orders/$id'),
          _dio.get('/orders/$id/remarks')
        ).wait;
        return OrderDetails.fromJson(
          details.data as Map<String, dynamic>,
          _rows(remarks.data).map(RemarkEntry.fromJson).toList(),
        );
      });

  /// Fetches tracking information for an order.
  @override
  Future<TrackingInfo> getTracking(String orderId) => guarded(() async {
        final res = await _dio.get('/orders/$orderId/tracking');
        return TrackingInfo.fromJson(res.data as Map<String, dynamic>);
      });

  /// Adds a remark to an order and returns it as a new entry.
  @override
  Future<RemarkEntry> addRemark(String orderId, String remark) =>
      guarded(() async {
        final res = await _dio
            .post('/orders/$orderId/remarks', data: {'remark': remark});
        final body = res.data as Map<String, dynamic>;

        // The server returns only the author, so the entry is built locally
        // using the current time.
        return RemarkEntry(
          body['remarked_by'] as String,
          remark,
          dateTimeText(DateTime.now().toIso8601String()),
          0,
        );
      });
}
