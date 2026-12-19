import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:pokedex/features/settings/domain/entities/app_theme_mode.dart';
import 'package:pokedex/features/settings/presentation/cubit/settings_cubit.dart';

import '../../helpers/in_memory_json_store.dart';

void main() {
  late InMemoryJsonStore summaries;
  late SettingsRepositoryImpl repository;

  setUp(() {
    summaries = InMemoryJsonStore();
    repository = SettingsRepositoryImpl(
      settings: InMemoryJsonStore(),
      pokemonSummaries: summaries,
      pokemonDetails: InMemoryJsonStore(),
    );
  });

  blocTest<SettingsCubit, SettingsState>(
    'changing the theme updates the state and saves it',
    build: () => SettingsCubit(repository),
    act: (cubit) => cubit.setThemeMode(AppThemeMode.dark),
    expect: () => const [
      SettingsState(themeMode: AppThemeMode.dark, offlinePokemonCount: 0),
    ],
    verify: (_) => expect(repository.themeMode, AppThemeMode.dark),
  );

  blocTest<SettingsCubit, SettingsState>(
    'follows the offline count as Pokemon are saved',
    build: () => SettingsCubit(repository),
    act: (_) => summaries.write('25', {'id': 25}),
    expect: () => const [
      SettingsState(themeMode: AppThemeMode.system, offlinePokemonCount: 1),
    ],
  );

  blocTest<SettingsCubit, SettingsState>(
    'clearing offline data sets the count to zero',
    setUp: () => summaries.write('25', {'id': 25}),
    build: () => SettingsCubit(repository),
    act: (cubit) => cubit.clearOfflineData(),
    expect: () => const [
      SettingsState(themeMode: AppThemeMode.system, offlinePokemonCount: 0),
    ],
  );
}
