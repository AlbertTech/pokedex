import 'package:pokedex/core/storage/json_store.dart';
import 'package:pokedex/features/settings/domain/entities/app_theme_mode.dart';
import 'package:pokedex/features/settings/domain/repositories/settings_repository.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  const SettingsRepositoryImpl({
    required this._settings,
    required this._pokemonSummaries,
    required this._pokemonDetails,
  });

  static const _themeKey = 'theme';

  final JsonStore _settings;
  final JsonStore _pokemonSummaries;
  final JsonStore _pokemonDetails;

  @override
  AppThemeMode get themeMode {
    final name = _settings.read(_themeKey)?['mode'] as String?;
    // An unknown value (say, from an older version) falls back to system.
    return AppThemeMode.values.asNameMap()[name] ?? AppThemeMode.system;
  }

  @override
  Future<void> saveThemeMode(AppThemeMode mode) =>
      _settings.write(_themeKey, {'mode': mode.name});

  @override
  int get offlinePokemonCount => _pokemonSummaries.length;

  @override
  Stream<int> watchOfflinePokemonCount() =>
      _pokemonSummaries.changes.map((_) => _pokemonSummaries.length);

  @override
  Future<void> clearOfflineData() async {
    await Future.wait([_pokemonSummaries.clear(), _pokemonDetails.clear()]);
  }
}
