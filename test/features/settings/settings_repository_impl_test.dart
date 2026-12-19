import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:pokedex/features/settings/domain/entities/app_theme_mode.dart';

import '../../helpers/in_memory_json_store.dart';

void main() {
  late InMemoryJsonStore settings;
  late InMemoryJsonStore summaries;
  late InMemoryJsonStore details;
  late SettingsRepositoryImpl repository;

  setUp(() {
    settings = InMemoryJsonStore();
    summaries = InMemoryJsonStore();
    details = InMemoryJsonStore();
    repository = SettingsRepositoryImpl(
      settings: settings,
      pokemonSummaries: summaries,
      pokemonDetails: details,
    );
  });

  test('the theme defaults to system', () {
    expect(repository.themeMode, AppThemeMode.system);
  });

  test('saves and reads back the theme', () async {
    await repository.saveThemeMode(AppThemeMode.dark);

    expect(repository.themeMode, AppThemeMode.dark);
  });

  test('an unknown saved theme falls back to system', () async {
    await settings.write('theme', {'mode': 'sepia'});

    expect(repository.themeMode, AppThemeMode.system);
  });

  test('counts the Pokemon saved for offline use', () async {
    await summaries.writeAll({
      '1': {'id': 1},
      '4': {'id': 4},
    });

    expect(repository.offlinePokemonCount, 2);
  });

  test('watchOfflinePokemonCount emits the new count', () async {
    final emitted = expectLater(
      repository.watchOfflinePokemonCount(),
      emits(1),
    );

    await summaries.write('25', {'id': 25});

    await emitted;
  });

  test('clearing offline data keeps favorites and settings', () async {
    await summaries.write('1', {'id': 1});
    await details.write('1', {'id': 1});
    await repository.saveThemeMode(AppThemeMode.light);

    await repository.clearOfflineData();

    expect(summaries.length, 0);
    expect(details.length, 0);
    expect(repository.themeMode, AppThemeMode.light);
  });
}
