import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:pokedex/core/constants/api_constants.dart';
import 'package:pokedex/core/network/dio_client.dart';
import 'package:pokedex/core/router/app_router.dart';
import 'package:pokedex/features/pokemon_list/data/datasources/pokemon_remote_data_source.dart';
import 'package:pokedex/features/pokemon_list/data/repositories/pokemon_list_repository_impl.dart';
import 'package:pokedex/features/pokemon_list/domain/repositories/pokemon_list_repository.dart';
import 'package:pokedex/features/pokemon_list/domain/usecases/get_pokemon_page.dart';
import 'package:pokedex/features/pokemon_list/presentation/bloc/pokemon_list_bloc.dart';

/// Service locator. Features register their data sources, repositories
/// and blocs here, so widgets never construct their own dependencies.
final GetIt sl = GetIt.instance;

Future<void> configureDependencies() async {
  sl
    // Core
    ..registerLazySingleton<Dio>(
      () => DioClient.create(baseUrl: ApiConstants.pokeApiBaseUrl),
    )
    ..registerLazySingleton<GoRouter>(AppRouter.create)
    // Pokemon list
    ..registerLazySingleton<PokemonRemoteDataSource>(
      () => PokemonRemoteDataSourceImpl(sl()),
    )
    ..registerLazySingleton<PokemonListRepository>(
      () => PokemonListRepositoryImpl(sl()),
    )
    ..registerLazySingleton(() => GetPokemonPage(sl()))
    // Factory: each screen gets a fresh bloc that it closes itself.
    ..registerFactory(() => PokemonListBloc(sl()));
}
