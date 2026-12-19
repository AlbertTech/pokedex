import 'package:equatable/equatable.dart';

/// One notification to schedule.
class PlannedReminder extends Equatable {
  const PlannedReminder({
    required this.id,
    required this.fireAt,
    required this.pokemonId,
  });

  /// Notification id; scheduling again with the same id replaces it.
  final int id;
  final DateTime fireAt;
  final int pokemonId;

  @override
  List<Object?> get props => [id, fireAt, pokemonId];
}
