import 'package:dio/dio.dart';
import 'package:go_router/go_router.dart';
import 'package:pokedex/app/di/local_stores.dart';
import 'package:pokedex/app/router/app_router.dart';
import 'package:pokedex/core/constants/api_constants.dart';
import 'package:pokedex/core/di/service_locator.dart';
import 'package:pokedex/core/network/dio_client.dart';
import 'package:pokedex/features/auth/auth_injection.dart';
import 'package:pokedex/features/daily_pokemon/daily_pokemon_injection.dart';
import 'package:pokedex/features/dashboard/dashboard_injection.dart';
import 'package:pokedex/features/favorites/favorites_injection.dart';
import 'package:pokedex/features/pokemon_detail/pokemon_detail_injection.dart';
import 'package:pokedex/features/pokemon_list/pokemon_list_injection.dart';
import 'package:pokedex/features/settings/settings_injection.dart';

/// The app layer is the only place that knows about every feature.
/// Each feature registers its own dependencies and gets its own store.
///
/// Storage is passed in so tests can use in-memory stores instead of Hive.
void configureDependencies(LocalStores stores) {
  sl
    ..registerLazySingleton<Dio>(
      () => DioClient.create(baseUrl: ApiConstants.pokeApiBaseUrl),
    )
    ..registerLazySingleton<GoRouter>(AppRouter.create);

  registerPokemonListDependencies(sl, cache: stores.pokemonSummaries);
  registerPokemonDetailDependencies(sl, cache: stores.pokemonDetails);
  registerFavoritesDependencies(sl, store: stores.favorites);
  registerDashboardDependencies(sl);
  registerAuthDependencies(sl);
  registerDailyPokemonDependencies(sl, settings: stores.settings);
  registerSettingsDependencies(
    sl,
    settings: stores.settings,
    pokemonSummaries: stores.pokemonSummaries,
    pokemonDetails: stores.pokemonDetails,
  );
}
