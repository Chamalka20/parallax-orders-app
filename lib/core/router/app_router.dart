import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:parallax_orders/core/di/injection.dart';
import 'package:parallax_orders/features/auth/domain/auth_repository.dart';
import 'package:parallax_orders/features/auth/presentation/pages/forgot_password_page.dart';
import 'package:parallax_orders/features/dashboard/presentation/dashboard_page.dart';
import 'package:parallax_orders/features/dashboard/presentation/status_statistics_page.dart';
import 'package:parallax_orders/features/orders/presentation/my_orders_page.dart';
import 'package:parallax_orders/features/orders/presentation/orders_list_page.dart';
import '../../features/auth/presentation/bloc/forgot_password_cubit.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/splash/presentation/splash_page.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: (_, __) => const SplashPage()),
    GoRoute(path: '/login', builder: (_, __) => const LoginPage()),
    GoRoute(path: '/dashboard', builder: (_, __) => const DashboardPage()),
    GoRoute(
      path: '/status-statistics',
      builder: (_, __) => const StatusStatisticsPage(),
    ),
    GoRoute(path: '/my-orders', builder: (_, __) => const MyOrdersPage()),
    GoRoute(
      path: '/orders',
      builder: (_, state) => OrdersListPage(
        status: state.uri.queryParameters['status'],
      ),
    ),
    GoRoute(
      path: '/forgot-password',
      builder: (_, __) => BlocProvider(
        create: (_) => ForgotPasswordCubit(sl<AuthRepository>()),
        child: const ForgotPasswordPage(),
      ),
    ),
  ],
);
