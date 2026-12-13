import 'package:flutter_test/flutter_test.dart';
import 'package:parallax_orders/core/errors/app_exception.dart';
import 'package:parallax_orders/features/orders/data/orders_repository_impl.dart';

import '../../helpers/fake_http.dart';
import '../../helpers/sample_data.dart';

void main() {
  group('OrdersRepositoryImpl', () {
    test('getSummary reads /orders/summary', () async {
      final f = fakeDio((_) => (
            200,
            {
              'data': [
                {'status': 'all', 'count': 3100},
                {'status': 'draft', 'count': 12},
              ]
            }
          ));

      final list = await OrdersRepositoryImpl(f.dio).getSummary();

      expect(f.adapter.requests.single.path, '/orders/summary');
      expect(list.map((c) => c.status), ['all', 'draft']);
      expect(list.last.count, 12);
    });

    test('getOrders sends the status filter', () async {
      final f = fakeDio((_) => (
            200,
            {
              'data': [
                {'id': 'CFC1', 'status': 'confirmed'}
              ]
            }
          ));

      final orders =
          await OrdersRepositoryImpl(f.dio).getOrders(status: 'confirmed');

      expect(f.adapter.requests.single.path, '/orders');
      expect(
          f.adapter.requests.single.queryParameters, {'status': 'confirmed'});
      expect(orders.single.id, 'CFC1');
    });

    test('getOrders without a status sends no filter', () async {
      final f = fakeDio((_) => (200, {'data': []}));

      final orders = await OrdersRepositoryImpl(f.dio).getOrders();

      expect(f.adapter.requests.single.queryParameters, isEmpty);
      expect(orders, isEmpty);
    });

    test('getOrderDetails loads the details and the remarks together',
        () async {
      final f = fakeDio((o) {
        if (o.path == '/orders/CFC0060300') return (200, orderDetailsJson);
        if (o.path == '/orders/CFC0060300/remarks') {
          return (
            200,
            {
              'data': [remarkJson]
            }
          );
        }
        return (404, {});
      });

      final d = await OrdersRepositoryImpl(f.dio).getOrderDetails('CFC0060300');

      expect(f.adapter.requests.map((r) => r.path),
          containsAll(['/orders/CFC0060300', '/orders/CFC0060300/remarks']));
      expect(d.id, 'CFC0060300');
      expect(d.remarks.single.remarkedBy, 'Mr. John Deo');
    });

    test('addRemark posts the text and returns the remark that was typed',
        () async {
      final f = fakeDio((_) => (
            201,
            {'id': 'R999', 'remarked_by': 'Iphone Store', 'remark': 'ignored'}
          ));

      final r =
          await OrdersRepositoryImpl(f.dio).addRemark('CFC0060300', 'Call me');

      final request = f.adapter.requests.single;
      expect(request.method, 'POST');
      expect(request.path, '/orders/CFC0060300/remarks');
      expect(request.data, {'remark': 'Call me'});
      expect(r.remark, 'Call me');
      expect(r.remarkedBy, 'Iphone Store');
      expect(r.readBy, 0);
    });

    test('getTracking reads /orders/{id}/tracking', () async {
      final f = fakeDio((_) => (200, trackingJson));

      final t = await OrdersRepositoryImpl(f.dio).getTracking('CFC0060300');

      expect(f.adapter.requests.single.path, '/orders/CFC0060300/tracking');
      expect(t.route.length, 3);
    });

    test('a failed request becomes an AppException', () async {
      final f = fakeDio((_) => (500, {'message': 'boom'}));

      await expectLater(
        OrdersRepositoryImpl(f.dio).getOrders(),
        throwsA(isA<AppException>()),
      );
    });
  });
}
