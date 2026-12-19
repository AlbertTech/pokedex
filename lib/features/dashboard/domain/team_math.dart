import 'package:pokedex/features/dashboard/domain/entities/team_stats.dart';
import 'package:pokedex/features/dashboard/domain/entities/type_count.dart';
import 'package:pokedex/features/pokemon_detail/domain/entities/pokemon_detail.dart';
import 'package:pokedex/shared/domain/pokemon_summary.dart';

/// Averages each base stat across the team.
TeamStats calculateTeamStats(List<PokemonDetail> team) {
  if (team.isEmpty) return const TeamStats();

  final totals = <String, int>{};
  for (final pokemon in team) {
    for (final stat in pokemon.stats) {
      totals[stat.name] = (totals[stat.name] ?? 0) + stat.baseStat;
    }
  }

  return TeamStats(
    averages: {
      for (final entry in totals.entries) entry.key: entry.value / team.length,
    },
    pokemonCount: team.length,
  );
}

/// How many of the team have each type, most common first. A dual-type
/// Pokemon counts once for each of its types.
List<TypeCount> countTypes(List<PokemonSummary> team) {
  final counts = <String, int>{};
  for (final pokemon in team) {
    for (final type in pokemon.types) {
      counts[type] = (counts[type] ?? 0) + 1;
    }
  }

  final result = [
    for (final entry in counts.entries)
      TypeCount(type: entry.key, count: entry.value),
  ];
  // Ties keep the order the types were first seen in.
  return result..sort((a, b) => b.count.compareTo(a.count));
}
