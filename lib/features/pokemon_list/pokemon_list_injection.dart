import 'package:get_it/get_it.dart';
import 'package:pokedex/features/pokemon_list/data/datasources/pokemon_remote_data_source.dart';
import 'package:pokedex/features/pokemon_list/data/repositories/pokemon_list_repository_impl.dart';
import 'package:pokedex/features/pokemon_list/domain/repositories/pokemon_list_repository.dart';
import 'package:pokedex/features/pokemon_list/domain/usecases/get_pokemon_page.dart';
import 'package:pokedex/features/pokemon_list/presentation/bloc/pokemon_list_bloc.dart';

void registerPokemonListDependencies(GetIt sl) {
  sl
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
