import 'package:pokedex/features/settings/domain/entities/app_theme_mode.dart';

abstract interface class SettingsRepository {
  AppThemeMode get themeMode;

  Future<void> saveThemeMode(AppThemeMode mode);

  /// How many Pokemon are saved on the device for offline use.
  int get offlinePokemonCount;

  /// Emits the new count whenever Pokemon are saved or cleared.
  Stream<int> watchOfflinePokemonCount();

  /// Deletes the saved list pages and detail screens. Favorites are kept.
  Future<void> clearOfflineData();
}
