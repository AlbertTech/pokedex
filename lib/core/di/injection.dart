import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:pokedex/core/constants/api_constants.dart';
import 'package:pokedex/core/network/dio_client.dart';
import 'package:pokedex/core/router/app_router.dart';

/// Service locator. Features register their data sources, repositories
/// and blocs here, so widgets never construct their own dependencies.
final GetIt sl = GetIt.instance;

Future<void> configureDependencies() async {
  sl
    // Core
    ..registerLazySingleton<Dio>(
      () => DioClient.create(baseUrl: ApiConstants.pokeApiBaseUrl),
    )
    ..registerLazySingleton<GoRouter>(AppRouter.create);
}
