part of 'daily_pokemon_cubit.dart';

class DailyPokemonState extends Equatable {
  const DailyPokemonState({
    this.settings = const ReminderSettings(),
    this.permissionDenied = false,
  });

  final ReminderSettings settings;

  /// The user turned the reminder on but notifications are blocked.
  final bool permissionDenied;

  @override
  List<Object?> get props => [settings, permissionDenied];
}
