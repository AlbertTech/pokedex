import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/core/utils/json_map.dart';
import 'package:pokedex/features/pokemon_detail/data/models/pokemon_detail_json.dart';
import 'package:pokedex/features/pokemon_detail/domain/entities/pokemon_detail.dart';

void main() {
  const detail = PokemonDetail(
    id: 1,
    name: 'bulbasaur',
    imageUrl: 'https://example.com/1.png',
    types: ['grass', 'poison'],
    heightMeters: 0.7,
    weightKg: 6.9,
    stats: [PokemonStat(name: 'hp', baseStat: 45)],
    abilities: ['overgrow', 'chlorophyll'],
    evolution: [
      EvolutionStage(id: 1, name: 'bulbasaur', imageUrl: 'a'),
      EvolutionStage(id: 2, name: 'ivysaur', imageUrl: 'b', minLevel: 16),
    ],
    genus: 'Seed Pokémon',
    flavorText: 'A strange seed was planted on its back at birth.',
  );

  // Through a real JSON string, the way it is stored on the device.
  PokemonDetail roundTrip(PokemonDetail value) => PokemonDetailJson.fromJson(
    jsonDecode(jsonEncode(PokemonDetailJson.toJson(value))) as JsonMap,
  );

  test('a saved detail reads back unchanged', () {
    expect(roundTrip(detail), detail);
  });

  test('keeps a missing description as null', () {
    const partial = PokemonDetail(
      id: 132,
      name: 'ditto',
      imageUrl: 'c',
      types: ['normal'],
      heightMeters: 0.3,
      weightKg: 4,
      stats: [],
      abilities: [],
      evolution: [],
    );

    expect(roundTrip(partial), partial);
  });
}
