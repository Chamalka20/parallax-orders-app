import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:parallax_orders/features/dashboard/data/dashboard_repository_impl.dart';
import 'package:parallax_orders/features/dashboard/domain/dashboard_repository.dart';
import 'package:parallax_orders/features/dashboard/presentation/bloc/dashboard_cubit.dart';
import 'package:parallax_orders/features/dashboard/presentation/bloc/status_stats_cubit.dart';
import 'package:parallax_orders/features/orders/data/orders_repository_impl.dart';
import 'package:parallax_orders/features/orders/domain/orders_repository.dart';
import 'package:parallax_orders/features/orders/presentation/bloc/order_details_cubit.dart';
import 'package:parallax_orders/features/orders/presentation/bloc/orders_list_cubit.dart';
import 'package:parallax_orders/features/orders/presentation/bloc/orders_summary_cubit.dart';
import 'package:parallax_orders/features/orders/presentation/bloc/tracking_cubit.dart';
import '../../features/auth/data/auth_repository_impl.dart';
import '../../features/auth/domain/auth_repository.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../network/dio_client.dart';

final sl = GetIt.instance;

Future<void> setupDi() async {
  sl.registerLazySingleton(() => const FlutterSecureStorage());
  sl.registerLazySingleton<Dio>(
    () => createDio(() => sl<FlutterSecureStorage>().read(key: 'auth_token')),
  );

  // Auth (unchanged)
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(sl<Dio>(), sl<FlutterSecureStorage>()),
  );
  sl.registerLazySingleton(() => AuthBloc(sl<AuthRepository>()));

  // Dashboard
  sl.registerLazySingleton<DashboardRepository>(
    () => DashboardRepositoryImpl(sl<Dio>()),
  );
  sl.registerFactory(() => DashboardCubit(sl<DashboardRepository>()));
  sl.registerFactory(() => StatusStatsCubit(sl<DashboardRepository>()));

  // // Orders
  sl.registerLazySingleton<OrdersRepository>(
    () => OrdersRepositoryImpl(sl<Dio>()),
  );
  sl.registerFactory(() => OrdersSummaryCubit(sl<OrdersRepository>()));
  sl.registerFactoryParam<OrdersListCubit, String?, void>(
    (status, _) => OrdersListCubit(sl<OrdersRepository>(), status: status),
  );
  sl.registerFactoryParam<OrderDetailsCubit, String, void>(
    (orderId, _) => OrderDetailsCubit(sl<OrdersRepository>(), orderId),
  );
  sl.registerFactoryParam<TrackingCubit, String, void>(
    (orderId, _) => TrackingCubit(sl<OrdersRepository>(), orderId),
  );
}
