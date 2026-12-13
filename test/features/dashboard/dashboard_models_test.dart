import 'package:flutter_test/flutter_test.dart';
import 'package:parallax_orders/features/dashboard/domain/dashboard_stats.dart';
import 'package:parallax_orders/features/dashboard/domain/status_statistic.dart';

import '../../helpers/sample_data.dart';

void main() {
  group('DashboardStats.fromJson', () {
    test('reads the order and finance numbers', () {
      final s = DashboardStats.fromJson(dashboardStatsJson);

      expect(s.ordersCount, 3100);
      expect(s.deliveryCharge, 4800);
      expect(s.invoiceValue, 234100);
      expect(s.pendingInvoice, 122300);
      expect(s.paidInvoiceValue, 678700);
      expect(s.approvedInvoice, 101100);
    });

    test('throws a TypeError when a section is missing', () {
      expect(() => DashboardStats.fromJson({}), throwsA(isA<TypeError>()));
    });
  });

  group('StatusStatistic.fromJson', () {
    test('reads status, orders, charge and ratio', () {
      final s = StatusStatistic.fromJson({
        'status': 'delivered',
        'orders': 7,
        'charge': 5100.0,
        'ratio': 6,
      });

      expect(s.status, 'delivered');
      expect(s.orders, 7);
      expect(s.charge, 5100.0);
      expect(s.ratio, 6);
    });
  });
}
