import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:parallax_orders/core/di/injection.dart';
import 'package:parallax_orders/features/auth/domain/auth_repository.dart';
import 'package:parallax_orders/features/auth/presentation/pages/forgot_password_page.dart';
import 'package:parallax_orders/features/dashboard/presentation/bloc/dashboard_cubit.dart';
import 'package:parallax_orders/features/dashboard/presentation/bloc/status_stats_cubit.dart';
import 'package:parallax_orders/features/dashboard/presentation/dashboard_page.dart';
import 'package:parallax_orders/features/dashboard/presentation/status_statistics_page.dart';
import 'package:parallax_orders/features/orders/presentation/bloc/orders_list_cubit.dart';
import 'package:parallax_orders/features/orders/presentation/bloc/orders_summary_cubit.dart';
import 'package:parallax_orders/features/orders/presentation/bloc/tracking_cubit.dart';
import 'package:parallax_orders/features/orders/presentation/my_orders_page.dart';
import 'package:parallax_orders/features/orders/presentation/order_tracking_page.dart';
import 'package:parallax_orders/features/orders/presentation/orders_list_page.dart';
import '../../features/auth/presentation/bloc/forgot_password_cubit.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/splash/presentation/splash_page.dart';

/// App router. Each stateful route wraps its page in a [BlocProvider];
/// `..load()` creates the Cubit and starts fetching its data.
final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    // Splash screen (app start)
    GoRoute(path: '/', builder: (_, __) => const SplashPage()),

    // Login screen
    GoRoute(path: '/login', builder: (_, __) => const LoginPage()),

    // Main dashboard
    GoRoute(
      path: '/dashboard',
      builder: (_, __) => BlocProvider(
        create: (_) => sl<DashboardCubit>()..load(),
        child: const DashboardPage(),
      ),
    ),

    // Order status statistics
    GoRoute(
      path: '/status-statistics',
      builder: (_, __) => BlocProvider(
        create: (_) => sl<StatusStatsCubit>()..load(),
        child: const StatusStatisticsPage(),
      ),
    ),

    // Summary of the user's orders
    GoRoute(
      path: '/my-orders',
      builder: (_, __) => BlocProvider(
        create: (_) => sl<OrdersSummaryCubit>()..load(),
        child: const MyOrdersPage(),
      ),
    ),

    // Orders list, optionally filtered: /orders?status=pending
    GoRoute(
      path: '/orders',
      builder: (_, state) {
        final status = state.uri.queryParameters['status'];
        return BlocProvider(
          create: (_) => sl<OrdersListCubit>(param1: status)..load(),
          child: OrdersListPage(status: status),
        );
      },
    ),

    // Track a single order: /orders/42/track
    GoRoute(
        path: '/orders/:id/track',
        builder: (_, state) {
          final id = state.pathParameters['id']!;
          return BlocProvider(
            create: (_) => sl<TrackingCubit>(param1: id)..load(),
            child: OrderTrackingPage(orderId: id),
          );
        }),

    // Forgot password screen
    GoRoute(
      path: '/forgot-password',
      builder: (_, __) => BlocProvider(
        create: (_) => ForgotPasswordCubit(sl<AuthRepository>()),
        child: const ForgotPasswordPage(),
      ),
    ),
  ],
);
