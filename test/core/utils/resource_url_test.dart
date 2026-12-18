import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/core/utils/resource_url.dart';

void main() {
  test(
    'reads the id from a resource URL, with or without a trailing slash',
    () {
      expect(
        idFromResourceUrl('https://pokeapi.co/api/v2/pokemon-species/25/'),
        25,
      );
      expect(
        idFromResourceUrl('https://pokeapi.co/api/v2/evolution-chain/1'),
        1,
      );
    },
  );
}
