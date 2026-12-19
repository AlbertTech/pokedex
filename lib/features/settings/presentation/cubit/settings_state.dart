part of 'settings_cubit.dart';

class SettingsState extends Equatable {
  const SettingsState({
    required this.themeMode,
    required this.offlinePokemonCount,
  });

  final AppThemeMode themeMode;
  final int offlinePokemonCount;

  SettingsState copyWith({AppThemeMode? themeMode, int? offlinePokemonCount}) {
    return SettingsState(
      themeMode: themeMode ?? this.themeMode,
      offlinePokemonCount: offlinePokemonCount ?? this.offlinePokemonCount,
    );
  }

  @override
  List<Object?> get props => [themeMode, offlinePokemonCount];
}
