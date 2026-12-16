import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/features/pokemon_list/data/models/pokemon_page_model.dart';

void main() {
  group('PokemonPageModel.fromJson', () {
    test('parses count, next and results', () {
      final model = PokemonPageModel.fromJson(const {
        'count': 1302,
        'next': 'https://pokeapi.co/api/v2/pokemon?offset=20&limit=20',
        'previous': null,
        'results': [
          {'name': 'bulbasaur', 'url': 'https://pokeapi.co/api/v2/pokemon/1/'},
          {'name': 'pikachu', 'url': 'https://pokeapi.co/api/v2/pokemon/25/'},
        ],
      });

      expect(model.count, 1302);
      expect(model.next, isNotNull);
      expect(model.results.map((r) => r.name), ['bulbasaur', 'pikachu']);
    });

    test('next is null on the last page', () {
      final model = PokemonPageModel.fromJson(const {
        'count': 0,
        'next': null,
        'results': <Map<String, dynamic>>[],
      });
      expect(model.next, isNull);
    });
  });

  group('NamedResourceModel.id', () {
    test('reads the id from the url, with or without a trailing slash', () {
      const withSlash = NamedResourceModel(
        name: 'pikachu',
        url: 'https://pokeapi.co/api/v2/pokemon/25/',
      );
      const withoutSlash = NamedResourceModel(
        name: 'pikachu',
        url: 'https://pokeapi.co/api/v2/pokemon/25',
      );
      expect(withSlash.id, 25);
      expect(withoutSlash.id, 25);
    });
  });
}
