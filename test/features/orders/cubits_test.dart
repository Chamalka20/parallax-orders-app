import 'package:flutter_test/flutter_test.dart';
import 'package:parallax_orders/core/errors/app_exception.dart';
import 'package:parallax_orders/core/state/view_state.dart';
import 'package:parallax_orders/features/dashboard/domain/dashboard_repository.dart';
import 'package:parallax_orders/features/dashboard/domain/dashboard_stats.dart';
import 'package:parallax_orders/features/dashboard/presentation/bloc/dashboard_cubit.dart';
import 'package:parallax_orders/features/orders/domain/order_details.dart';
import 'package:parallax_orders/features/orders/domain/order_summary.dart';
import 'package:parallax_orders/features/orders/domain/orders_repository.dart';
import 'package:parallax_orders/features/orders/presentation/bloc/order_details_cubit.dart';
import 'package:parallax_orders/features/orders/presentation/bloc/orders_list_cubit.dart';

import '../../helpers/sample_data.dart';

/// `Fake` makes every method we do not write throw, so each test only
/// needs the methods it uses.
class _FakeDashboardRepo extends Fake implements DashboardRepository {
  _FakeDashboardRepo({this.error});

  Object? error; // set to null to make the next call succeed

  @override
  Future<DashboardStats> getStats() async {
    if (error != null) throw error!;
    return DashboardStats.fromJson(dashboardStatsJson);
  }
}

class _FakeOrdersRepo extends Fake implements OrdersRepository {
  _FakeOrdersRepo({this.addError});

  final Object? addError;
  String? statusAsked;

  @override
  Future<List<OrderSummary>> getOrders({String? status}) async {
    statusAsked = status;
    return [const OrderSummary('CFC1', 'confirmed')];
  }

  @override
  Future<OrderDetails> getOrderDetails(String id) async =>
      OrderDetails.fromJson(
          orderDetailsJson, [RemarkEntry.fromJson(remarkJson)]);

  @override
  Future<RemarkEntry> addRemark(String orderId, String remark) async {
    if (addError != null) throw addError!;
    return RemarkEntry('Me', remark, '01/01/2026 10:00', 0);
  }
}

/// Lets the cubit's stream deliver its events before we check them.
Future<void> settle() => Future<void>.delayed(Duration.zero);

void main() {
  group('LoadCubit (through DashboardCubit)', () {
    test('starts loading', () {
      expect(DashboardCubit(_FakeDashboardRepo()).state,
          isA<ViewLoading<DashboardStats>>());
    });

    test('emits loading, then loaded with the data', () async {
      final cubit = DashboardCubit(_FakeDashboardRepo());
      final states = <ViewState<DashboardStats>>[];
      cubit.stream.listen(states.add);

      await cubit.load();
      await settle();

      expect(states, [
        isA<ViewLoading<DashboardStats>>(),
        isA<ViewLoaded<DashboardStats>>(),
      ]);
      expect(
          (states.last as ViewLoaded<DashboardStats>).data.ordersCount, 3100);
    });

    test('shows the message of an AppException', () async {
      final cubit = DashboardCubit(_FakeDashboardRepo(
          error: const AppException('No internet connection.')));

      await cubit.load();

      final state = cubit.state as ViewFailure<DashboardStats>;
      expect(state.message, 'No internet connection.');
    });

    test('shows a generic message for any other error', () async {
      final cubit =
          DashboardCubit(_FakeDashboardRepo(error: StateError('oops')));

      await cubit.load();

      final state = cubit.state as ViewFailure<DashboardStats>;
      expect(state.message, 'Something went wrong.');
    });

    test('can load again after a failure (Retry)', () async {
      final repo = _FakeDashboardRepo(error: StateError('oops'));
      final cubit = DashboardCubit(repo);
      await cubit.load();
      expect(cubit.state, isA<ViewFailure<DashboardStats>>());

      repo.error = null; // the problem is fixed
      await cubit.load();

      expect(cubit.state, isA<ViewLoaded<DashboardStats>>());
    });
  });

  group('OrdersListCubit', () {
    test('asks the repository for its status filter', () async {
      final repo = _FakeOrdersRepo();
      final cubit = OrdersListCubit(repo, status: 'confirmed');

      await cubit.load();

      expect(repo.statusAsked, 'confirmed');
      final state = cubit.state as ViewLoaded<List<OrderSummary>>;
      expect(state.data.single.id, 'CFC1');
    });
  });

  group('OrderDetailsCubit.addRemark', () {
    test('adds the new remark at the top of the loaded order', () async {
      final cubit = OrderDetailsCubit(_FakeOrdersRepo(), 'CFC0060300');
      await cubit.load();

      await cubit.addRemark('Call before delivery');

      final order = (cubit.state as ViewLoaded<OrderDetails>).data;
      expect(order.remarks.map((r) => r.remark),
          ['Call before delivery', 'Stock sold out']);
    });

    test('does nothing before the order has loaded', () async {
      final cubit = OrderDetailsCubit(_FakeOrdersRepo(), 'CFC0060300');

      await cubit.addRemark('Too early');

      expect(cubit.state, isA<ViewLoading<OrderDetails>>());
    });

    test('rethrows a failure and keeps the old remarks', () async {
      final cubit = OrderDetailsCubit(
        _FakeOrdersRepo(addError: const AppException('Could not save.')),
        'CFC0060300',
      );
      await cubit.load();

      await expectLater(
        cubit.addRemark('Will fail'),
        throwsA(isA<AppException>()),
      );

      final order = (cubit.state as ViewLoaded<OrderDetails>).data;
      expect(order.remarks.single.remark, 'Stock sold out');
    });
  });
}
