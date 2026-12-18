import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/features/pokemon_detail/data/models/evolution_chain_model.dart';
import 'package:pokedex/features/pokemon_detail/data/models/pokemon_model.dart';
import 'package:pokedex/features/pokemon_detail/domain/entities/pokemon_detail.dart';

Map<String, dynamic> _named(String name) => {'name': name, 'url': ''};

void main() {
  group('PokemonModel.fromJson', () {
    test('reads types, stats, abilities and size', () {
      final model = PokemonModel.fromJson({
        'id': 25,
        'name': 'pikachu',
        'height': 4,
        'weight': 60,
        'types': [
          {'slot': 1, 'type': _named('electric')},
        ],
        'stats': [
          {'base_stat': 35, 'stat': _named('hp')},
          {'base_stat': 90, 'stat': _named('speed')},
        ],
        'abilities': [
          {'ability': _named('static')},
          {'ability': _named('lightning-rod')},
        ],
      });

      expect(model.types, ['electric']);
      expect(model.stats, const [
        PokemonStat(name: 'hp', baseStat: 35),
        PokemonStat(name: 'speed', baseStat: 90),
      ]);
      expect(model.abilities, ['static', 'lightning-rod']);
      expect(model.height, 4);
    });
  });

  group('SpeciesModel.fromJson', () {
    test('picks the English entries and cleans the game text', () {
      final model = SpeciesModel.fromJson({
        'genera': [
          {'genus': 'Souris', 'language': _named('fr')},
          {'genus': 'Mouse Pokémon', 'language': _named('en')},
        ],
        'flavor_text_entries': [
          {'flavor_text': 'Texte', 'language': _named('fr')},
          {
            'flavor_text': 'When several of\nthese POKéMON\fgather,',
            'language': _named('en'),
          },
        ],
        'evolution_chain': {
          'url': 'https://pokeapi.co/api/v2/evolution-chain/10/',
        },
      });

      expect(model.genus, 'Mouse Pokémon');
      expect(model.flavorText, 'When several of these POKéMON gather,');
      expect(
        model.evolutionChainUrl,
        'https://pokeapi.co/api/v2/evolution-chain/10/',
      );
    });

    test('leaves fields empty when there is no English entry', () {
      final model = SpeciesModel.fromJson({
        'genera': <dynamic>[],
        'flavor_text_entries': <dynamic>[],
        'evolution_chain': null,
      });
      expect(model.genus, isNull);
      expect(model.flavorText, isNull);
      expect(model.evolutionChainUrl, isNull);
    });
  });

  group('parseEvolutionChain', () {
    Map<String, dynamic> node(
      int id,
      String name,
      List<Map<String, dynamic>> next, {
      int? level,
    }) => {
      'species': {
        'name': name,
        'url': 'https://pokeapi.co/api/v2/pokemon-species/$id/',
      },
      'evolution_details': level == null
          ? <dynamic>[]
          : [
              {'min_level': level},
            ],
      'evolves_to': next,
    };

    test('flattens a linear chain in order, with levels', () {
      final stages = parseEvolutionChain({
        'chain': node(1, 'bulbasaur', [
          node(2, 'ivysaur', [node(3, 'venusaur', [], level: 32)], level: 16),
        ]),
      });

      expect(stages.map((s) => s.name), ['bulbasaur', 'ivysaur', 'venusaur']);
      expect(stages.map((s) => s.minLevel), [null, 16, 32]);
    });

    test('lists every branch of a branching chain', () {
      final stages = parseEvolutionChain({
        'chain': node(133, 'eevee', [
          node(134, 'vaporeon', []),
          node(135, 'jolteon', []),
          node(136, 'flareon', []),
        ]),
      });

      expect(stages.map((s) => s.id), [133, 134, 135, 136]);
    });
  });
}
