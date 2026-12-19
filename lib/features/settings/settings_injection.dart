import 'package:get_it/get_it.dart';
import 'package:pokedex/core/storage/json_store.dart';
import 'package:pokedex/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:pokedex/features/settings/domain/repositories/settings_repository.dart';
import 'package:pokedex/features/settings/presentation/cubit/settings_cubit.dart';

void registerSettingsDependencies(
  GetIt sl, {
  required JsonStore settings,
  required JsonStore pokemonSummaries,
  required JsonStore pokemonDetails,
}) {
  sl
    ..registerLazySingleton<SettingsRepository>(
      () => SettingsRepositoryImpl(
        settings: settings,
        pokemonSummaries: pokemonSummaries,
        pokemonDetails: pokemonDetails,
      ),
    )
    // Factory, but the app creates it once at the root and shares it.
    ..registerFactory(() => SettingsCubit(sl()));
}
