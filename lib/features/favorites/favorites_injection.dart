import 'package:get_it/get_it.dart';
import 'package:pokedex/core/storage/json_store.dart';
import 'package:pokedex/features/favorites/data/repositories/favorites_repository_impl.dart';
import 'package:pokedex/features/favorites/domain/repositories/favorites_repository.dart';
import 'package:pokedex/features/favorites/presentation/cubit/favorites_cubit.dart';

void registerFavoritesDependencies(GetIt sl, {required JsonStore store}) {
  sl
    ..registerLazySingleton<FavoritesRepository>(
      () => FavoritesRepositoryImpl(store),
    )
    // Factory, but the app creates it once at the root and shares it.
    ..registerFactory(() => FavoritesCubit(sl()));
}
