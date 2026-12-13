import 'package:flutter_test/flutter_test.dart';
import 'package:parallax_orders/features/orders/domain/order_details.dart';
import 'package:parallax_orders/features/orders/domain/order_summary.dart';
import 'package:parallax_orders/features/orders/domain/order_tracking.dart';

import '../../helpers/sample_data.dart';

void main() {
  group('OrderCount and OrderSummary', () {
    test('OrderCount.fromJson', () {
      final c = OrderCount.fromJson({'status': 'confirmed', 'count': 234100});
      expect(c.status, 'confirmed');
      expect(c.count, 234100);
    });

    test('OrderSummary.fromJson', () {
      final o = OrderSummary.fromJson({'id': 'CFC0060300', 'status': 'delivered'});
      expect(o.id, 'CFC0060300');
      expect(o.status, 'delivered');
    });
  });

  group('RemarkEntry.fromJson', () {
    test('formats the date for display', () {
      final r = RemarkEntry.fromJson(remarkJson);

      expect(r.remarkedBy, 'Mr. John Deo');
      expect(r.remark, 'Stock sold out');
      expect(r.date, '08/06/2023 20:28');
      expect(r.readBy, 1);
    });
  });

  group('OrderDetails.fromJson', () {
    final remarks = [RemarkEntry.fromJson(remarkJson)];
    final details = OrderDetails.fromJson(orderDetailsJson, remarks);

    test('builds the summary lines', () {
      expect(details.id, 'CFC0060300');
      expect(details.summaryLines, [
        'COD: Rs.250',
        'Weight: 1kg',
        'Created on: 02/06/2023 14:49',
      ]);
    });

    test('builds the merchant and customer lines', () {
      expect(details.merchantLines, [
        'Iphone Store',
        'MC-0002',
        'Pickup Address: 280, Duplication Road, Colombo',
        'Origin City: Nugegoda',
        'Origin Warehouse: Trans Express',
      ]);
      expect(details.customerLines, [
        'Mr. John Deo',
        'Nugegoda',
        'john@gmail.com',
        '0777678340',
        'Destination City: Colombo 01',
        'Destination Warehouse: Trans Express',
      ]);
    });

    test('reads both histories, with and without an avatar', () {
      expect(details.orderHistory.single.title, 'CONFIRMED');
      expect(details.orderHistory.single.users, ['Demo Admin', 'Super Admin']);
      expect(details.orderHistory.single.avatarUrl, 'https://i.pravatar.cc/100?img=3');
      expect(details.invoiceHistory.single.avatarUrl, isNull);
    });

    test('keeps the remarks it was given', () {
      expect(details.remarks.single.remark, 'Stock sold out');
    });

    test('withRemark puts the new remark first and keeps the rest', () {
      const added = RemarkEntry('Me', 'Call before delivery', '01/01/2026 10:00', 0);

      final updated = details.withRemark(added);

      expect(updated.remarks.map((r) => r.remark),
          ['Call before delivery', 'Stock sold out']);
      expect(updated.id, details.id);
      expect(updated.merchantLines, details.merchantLines);
    });
  });

  group('TrackingInfo.fromJson', () {
    final t = TrackingInfo.fromJson(trackingJson);

    test('reads the order, rider and places', () {
      expect(t.orderId, 'CFC0060300');
      expect(t.status, 'confirmed');
      expect(t.riderName, 'Test 09 Rider');
      expect(t.riderPhone, '0771234567');
      expect(t.origin.name, 'Nugegoda Warehouse');
      expect(t.destination.point.latitude, 6.9344);
    });

    test('reads the route and the current position', () {
      expect(t.route.length, 3);
      expect(t.route.first.latitude, 6.8649);
      expect(t.route.last.longitude, 79.8428);
      expect(t.currentIndex, 1);
    });

    test('formats the event times', () {
      expect(t.events.single.title, 'Out for delivery');
      expect(t.events.single.time, '03/06/2023 09:05');
    });
  });
}
