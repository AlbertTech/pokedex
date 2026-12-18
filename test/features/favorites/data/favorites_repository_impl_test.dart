import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/features/favorites/data/repositories/favorites_repository_impl.dart';
import 'package:pokedex/shared/domain/pokemon_summary.dart';

import '../../../helpers/in_memory_json_store.dart';

void main() {
  late FavoritesRepositoryImpl repository;
  late DateTime clock;

  const bulbasaur = PokemonSummary(
    id: 1,
    name: 'bulbasaur',
    types: ['grass', 'poison'],
    imageUrl: 'https://example.com/1.png',
  );
  const pikachu = PokemonSummary(
    id: 25,
    name: 'pikachu',
    types: ['electric'],
    imageUrl: 'https://example.com/25.png',
  );

  setUp(() {
    clock = DateTime(2026);
    repository = FavoritesRepositoryImpl(InMemoryJsonStore(), now: () => clock);
  });

  Future<void> addAt(PokemonSummary pokemon, int minute) {
    clock = DateTime(2026, 1, 1, 0, minute);
    return repository.add(pokemon);
  }

  test('starts empty', () {
    expect(repository.getFavorites(), isEmpty);
  });

  test('lists the newest favorite first', () async {
    await addAt(bulbasaur, 1);
    await addAt(pikachu, 2);

    expect(repository.getFavorites(), [pikachu, bulbasaur]);
  });

  test('adding the same Pokemon twice keeps one copy', () async {
    await addAt(pikachu, 1);
    await addAt(pikachu, 2);

    expect(repository.getFavorites(), [pikachu]);
  });

  test('removes by id', () async {
    await addAt(bulbasaur, 1);
    await addAt(pikachu, 2);

    await repository.remove(1);

    expect(repository.getFavorites(), [pikachu]);
  });

  test('watchFavorites emits the new list after a change', () async {
    final emitted = expectLater(repository.watchFavorites(), emits([pikachu]));

    await repository.add(pikachu);

    await emitted;
  });
}
