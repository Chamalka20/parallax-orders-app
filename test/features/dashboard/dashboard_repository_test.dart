import 'package:flutter_test/flutter_test.dart';
import 'package:parallax_orders/core/errors/app_exception.dart';
import 'package:parallax_orders/features/dashboard/data/dashboard_repository_impl.dart';

import '../../helpers/fake_http.dart';
import '../../helpers/sample_data.dart';

void main() {
  group('DashboardRepositoryImpl', () {
    test('getStats calls /dashboard/stats and parses the answer', () async {
      final f = fakeDio((_) => (200, dashboardStatsJson));

      final stats = await DashboardRepositoryImpl(f.dio).getStats();

      expect(f.adapter.requests.single.path, '/dashboard/stats');
      expect(stats.ordersCount, 3100);
      expect(stats.approvedInvoice, 101100);
    });

    test('getStatusStats calls /status-stats and parses the list', () async {
      final f = fakeDio((_) => (
            200,
            {
              'data': [
                {
                  'status': 'picked_up',
                  'orders': 12,
                  'charge': 8120.0,
                  'ratio': 11
                },
                {
                  'status': 'delivered',
                  'orders': 7,
                  'charge': 5100.0,
                  'ratio': 6
                },
              ]
            }
          ));

      final list = await DashboardRepositoryImpl(f.dio).getStatusStats();

      expect(f.adapter.requests.single.path, '/status-stats');
      expect(list.map((s) => s.status), ['picked_up', 'delivered']);
      expect(list.first.orders, 12);
    });

    test('a server error becomes an AppException', () async {
      final f = fakeDio((_) => (500, {'message': 'boom'}));

      await expectLater(
        DashboardRepositoryImpl(f.dio).getStats(),
        throwsA(isA<AppException>()
            .having((e) => e.message, 'message', 'Something went wrong.')),
      );
    });

    test('an unexpected answer becomes an AppException', () async {
      final f = fakeDio((_) => (200, {'unexpected': true}));

      await expectLater(
        DashboardRepositoryImpl(f.dio).getStats(),
        throwsA(isA<AppException>().having(
            (e) => e.message, 'message', 'Unexpected response from server.')),
      );
    });
  });
}
