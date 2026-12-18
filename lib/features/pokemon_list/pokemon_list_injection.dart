import 'package:get_it/get_it.dart';
import 'package:pokedex/core/storage/json_store.dart';
import 'package:pokedex/features/pokemon_list/data/datasources/pokemon_local_data_source.dart';
import 'package:pokedex/features/pokemon_list/data/datasources/pokemon_remote_data_source.dart';
import 'package:pokedex/features/pokemon_list/data/repositories/pokemon_list_repository_impl.dart';
import 'package:pokedex/features/pokemon_list/domain/repositories/pokemon_list_repository.dart';
import 'package:pokedex/features/pokemon_list/domain/usecases/get_pokemon_page.dart';
import 'package:pokedex/features/pokemon_list/presentation/bloc/pokemon_list_bloc.dart';

void registerPokemonListDependencies(GetIt sl, {required JsonStore cache}) {
  sl
    ..registerLazySingleton<PokemonRemoteDataSource>(
      () => PokemonRemoteDataSourceImpl(sl()),
    )
    ..registerLazySingleton(() => PokemonListLocalDataSource(cache))
    ..registerLazySingleton<PokemonListRepository>(
      () => PokemonListRepositoryImpl(sl(), sl()),
    )
    ..registerLazySingleton(() => GetPokemonPage(sl()))
    // Factory: each screen gets a fresh bloc that it closes itself.
    ..registerFactory(() => PokemonListBloc(sl()));
}
