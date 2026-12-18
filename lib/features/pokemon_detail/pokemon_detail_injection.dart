import 'package:get_it/get_it.dart';
import 'package:pokedex/features/pokemon_detail/data/datasources/pokemon_detail_remote_data_source.dart';
import 'package:pokedex/features/pokemon_detail/data/repositories/pokemon_detail_repository_impl.dart';
import 'package:pokedex/features/pokemon_detail/domain/repositories/pokemon_detail_repository.dart';
import 'package:pokedex/features/pokemon_detail/domain/usecases/get_pokemon_detail.dart';
import 'package:pokedex/features/pokemon_detail/presentation/cubit/pokemon_detail_cubit.dart';

void registerPokemonDetailDependencies(GetIt sl) {
  sl
    ..registerLazySingleton<PokemonDetailRemoteDataSource>(
      () => PokemonDetailRemoteDataSourceImpl(sl()),
    )
    ..registerLazySingleton<PokemonDetailRepository>(
      () => PokemonDetailRepositoryImpl(sl()),
    )
    ..registerLazySingleton(() => GetPokemonDetail(sl()))
    ..registerFactory(() => PokemonDetailCubit(sl()));
}
