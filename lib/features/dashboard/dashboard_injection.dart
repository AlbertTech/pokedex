import 'package:get_it/get_it.dart';
import 'package:pokedex/features/dashboard/data/datasources/dashboard_remote_data_source.dart';
import 'package:pokedex/features/dashboard/data/repositories/dashboard_repository_impl.dart';
import 'package:pokedex/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:pokedex/features/dashboard/presentation/cubit/dashboard_cubit.dart';

void registerDashboardDependencies(GetIt sl) {
  sl
    ..registerLazySingleton<DashboardRemoteDataSource>(
      () => DashboardRemoteDataSourceImpl(sl()),
    )
    // Singleton, so the type counts are kept between visits to the tab.
    ..registerLazySingleton<DashboardRepository>(
      () => DashboardRepositoryImpl(sl(), sl()),
    )
    ..registerFactory(() => DashboardCubit(sl()));
}
