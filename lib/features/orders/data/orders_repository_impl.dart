import 'package:dio/dio.dart';
import 'package:parallax_orders/core/utils/formatters.dart';
import 'package:parallax_orders/features/orders/domain/order_tracking.dart';

import '../../../core/network/guarded_call.dart';
import '../domain/order_details.dart';
import '../domain/order_summary.dart';
import '../domain/orders_repository.dart';

class OrdersRepositoryImpl implements OrdersRepository {
  OrdersRepositoryImpl(this._dio);

  final Dio _dio;

  List<Map<String, dynamic>> _rows(Object? body) =>
      ((body as Map<String, dynamic>)['data'] as List)
          .cast<Map<String, dynamic>>();

  @override
  Future<List<OrderCount>> getSummary() => guarded(() async {
        final res = await _dio.get('/orders/summary');
        return _rows(res.data).map(OrderCount.fromJson).toList();
      });

  @override
  Future<List<OrderSummary>> getOrders({String? status}) => guarded(() async {
        final res = await _dio.get('/orders',
            queryParameters: {if (status != null) 'status': status});
        return _rows(res.data).map(OrderSummary.fromJson).toList();
      });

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

  @override
  Future<TrackingInfo> getTracking(String orderId) => guarded(() async {
        final res = await _dio.get('/orders/$orderId/tracking');
        return TrackingInfo.fromJson(res.data as Map<String, dynamic>);
      });

  @override
  Future<RemarkEntry> addRemark(String orderId, String remark) =>
      guarded(() async {
        final res = await _dio
            .post('/orders/$orderId/remarks', data: {'remark': remark});
        final body = res.data as Map<String, dynamic>;

        return RemarkEntry(
          body['remarked_by'] as String,
          remark,
          dateTimeText(DateTime.now().toIso8601String()),
          0,
        );
      });
}
