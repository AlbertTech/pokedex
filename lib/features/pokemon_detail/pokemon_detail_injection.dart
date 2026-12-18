import 'package:get_it/get_it.dart';
import 'package:pokedex/core/storage/json_store.dart';
import 'package:pokedex/features/pokemon_detail/data/datasources/pokemon_detail_local_data_source.dart';
import 'package:pokedex/features/pokemon_detail/data/datasources/pokemon_detail_remote_data_source.dart';
import 'package:pokedex/features/pokemon_detail/data/repositories/pokemon_detail_repository_impl.dart';
import 'package:pokedex/features/pokemon_detail/domain/repositories/pokemon_detail_repository.dart';
import 'package:pokedex/features/pokemon_detail/domain/usecases/get_pokemon_detail.dart';
import 'package:pokedex/features/pokemon_detail/presentation/cubit/pokemon_detail_cubit.dart';

void registerPokemonDetailDependencies(GetIt sl, {required JsonStore cache}) {
  sl
    ..registerLazySingleton<PokemonDetailRemoteDataSource>(
      () => PokemonDetailRemoteDataSourceImpl(sl()),
    )
    ..registerLazySingleton(() => PokemonDetailLocalDataSource(cache))
    ..registerLazySingleton<PokemonDetailRepository>(
      () => PokemonDetailRepositoryImpl(sl(), sl()),
    )
    ..registerLazySingleton(() => GetPokemonDetail(sl()))
    ..registerFactory(() => PokemonDetailCubit(sl()));
}
