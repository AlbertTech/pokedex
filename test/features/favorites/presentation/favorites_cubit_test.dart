import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/features/favorites/data/repositories/favorites_repository_impl.dart';
import 'package:pokedex/features/favorites/presentation/cubit/favorites_cubit.dart';
import 'package:pokedex/shared/domain/pokemon_summary.dart';

import '../../../helpers/in_memory_json_store.dart';

void main() {
  late FavoritesRepositoryImpl repository;

  const pikachu = PokemonSummary(
    id: 25,
    name: 'pikachu',
    types: ['electric'],
    imageUrl: 'https://example.com/25.png',
  );

  setUp(() => repository = FavoritesRepositoryImpl(InMemoryJsonStore()));

  test('starts with what is already saved', () async {
    await repository.add(pikachu);

    final cubit = FavoritesCubit(repository);

    expect(cubit.state.items, [pikachu]);
    expect(cubit.state.contains(25), isTrue);
    await cubit.close();
  });

  blocTest<FavoritesCubit, FavoritesState>(
    'toggle adds a Pokemon that is not a favorite',
    build: () => FavoritesCubit(repository),
    act: (cubit) => cubit.toggle(pikachu),
    expect: () => const [
      FavoritesState([pikachu]),
    ],
  );

  blocTest<FavoritesCubit, FavoritesState>(
    'toggle removes a Pokemon that is already a favorite',
    setUp: () => repository.add(pikachu),
    build: () => FavoritesCubit(repository),
    act: (cubit) => cubit.toggle(pikachu),
    expect: () => const [FavoritesState([])],
  );

  blocTest<FavoritesCubit, FavoritesState>(
    'follows changes made outside the cubit',
    build: () => FavoritesCubit(repository),
    act: (_) => repository.add(pikachu),
    expect: () => const [
      FavoritesState([pikachu]),
    ],
  );
}
