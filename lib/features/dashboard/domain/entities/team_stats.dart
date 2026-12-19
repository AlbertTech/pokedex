import 'package:equatable/equatable.dart';

/// Average base stats of the user's favorites.
class TeamStats extends Equatable {
  const TeamStats({this.averages = const {}, this.pokemonCount = 0});

  /// PokéAPI stat name ('hp', 'attack', ...) to its average, in API order.
  final Map<String, double> averages;

  /// How many favorites the averages are based on. Can be lower than the
  /// number of favorites if some could not be loaded.
  final int pokemonCount;

  bool get isEmpty => pokemonCount == 0;

  @override
  List<Object?> get props => [averages, pokemonCount];
}
