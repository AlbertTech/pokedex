import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/features/dashboard/domain/entities/team_stats.dart';
import 'package:pokedex/features/dashboard/domain/entities/type_count.dart';
import 'package:pokedex/features/dashboard/domain/team_math.dart';
import 'package:pokedex/features/pokemon_detail/domain/entities/pokemon_detail.dart';
import 'package:pokedex/shared/domain/pokemon_summary.dart';

PokemonDetail _withStats(int id, int hp, int speed) => PokemonDetail(
  id: id,
  name: 'pokemon-$id',
  imageUrl: '',
  types: const ['normal'],
  heightMeters: 1,
  weightKg: 1,
  stats: [
    PokemonStat(name: 'hp', baseStat: hp),
    PokemonStat(name: 'speed', baseStat: speed),
  ],
  abilities: const [],
  evolution: const [],
);

PokemonSummary _withTypes(int id, List<String> types) =>
    PokemonSummary(id: id, name: 'pokemon-$id', types: types, imageUrl: '');

void main() {
  group('calculateTeamStats', () {
    test('averages each stat across the team', () {
      final stats = calculateTeamStats([
        _withStats(1, 40, 90),
        _withStats(2, 60, 50),
      ]);

      expect(stats.averages, {'hp': 50.0, 'speed': 70.0});
      expect(stats.pokemonCount, 2);
    });

    test('an empty team has no stats', () {
      expect(calculateTeamStats(const []), const TeamStats());
    });
  });

  group('countTypes', () {
    test('counts each type once per Pokemon, most common first', () {
      final counts = countTypes([
        _withTypes(1, ['grass', 'poison']),
        _withTypes(4, ['fire']),
        _withTypes(6, ['fire', 'flying']),
      ]);

      expect(counts.first, const TypeCount(type: 'fire', count: 2));
      expect(counts, hasLength(4));
    });

    test('an empty team has no types', () {
      expect(countTypes(const []), isEmpty);
    });
  });
}
