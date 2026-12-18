import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pokedex/core/error/failures.dart';
import 'package:pokedex/features/pokemon_detail/data/datasources/pokemon_detail_local_data_source.dart';
import 'package:pokedex/features/pokemon_detail/data/datasources/pokemon_detail_remote_data_source.dart';
import 'package:pokedex/features/pokemon_detail/data/models/pokemon_model.dart';
import 'package:pokedex/features/pokemon_detail/data/repositories/pokemon_detail_repository_impl.dart';
import 'package:pokedex/features/pokemon_detail/domain/entities/pokemon_detail.dart';

import '../../../../helpers/in_memory_json_store.dart';

class _MockRemote extends Mock implements PokemonDetailRemoteDataSource {}

void main() {
  late _MockRemote remote;
  late PokemonDetailRepositoryImpl repository;

  const pokemon = PokemonModel(
    id: 1,
    name: 'bulbasaur',
    height: 7,
    weight: 69,
    types: ['grass', 'poison'],
    stats: [PokemonStat(name: 'hp', baseStat: 45)],
    abilities: ['overgrow'],
  );
  const species = SpeciesModel(
    genus: 'Seed Pokémon',
    flavorText: 'A strange seed was planted on its back at birth.',
    evolutionChainUrl: 'https://pokeapi.co/api/v2/evolution-chain/1/',
  );
  const chain = [
    EvolutionStage(id: 1, name: 'bulbasaur', imageUrl: 'a'),
    EvolutionStage(id: 2, name: 'ivysaur', imageUrl: 'b', minLevel: 16),
  ];

  DioException dioError(DioExceptionType type) => DioException(
    requestOptions: RequestOptions(path: 'pokemon/1'),
    type: type,
  );

  setUp(() {
    remote = _MockRemote();
    repository = PokemonDetailRepositoryImpl(
      remote,
      PokemonDetailLocalDataSource(InMemoryJsonStore()),
    );
    when(() => remote.fetchPokemon(1)).thenAnswer((_) async => pokemon);
    when(() => remote.fetchSpecies(1)).thenAnswer((_) async => species);
    when(
      () => remote.fetchEvolutionChain(species.evolutionChainUrl!),
    ).thenAnswer((_) async => chain);
  });

  PokemonDetail detailOf(Either<Failure, PokemonDetail> result) =>
      result.getOrElse((_) => throw StateError('expected Right'));

  test('combines pokemon, species and evolution, converting units', () async {
    final detail = detailOf(await repository.getDetail(1));

    expect(detail.heightMeters, 0.7);
    expect(detail.weightKg, 6.9);
    expect(detail.genus, 'Seed Pokémon');
    expect(detail.evolution, chain);
  });

  test(
    'still succeeds without species data, just with no description',
    () async {
      when(
        () => remote.fetchSpecies(1),
      ).thenThrow(dioError(DioExceptionType.badResponse));

      final detail = detailOf(await repository.getDetail(1));

      expect(detail.flavorText, isNull);
      expect(detail.evolution, isEmpty);
      verifyNever(() => remote.fetchEvolutionChain(any()));
    },
  );

  test('still succeeds if only the evolution chain fails', () async {
    when(
      () => remote.fetchEvolutionChain(any()),
    ).thenThrow(dioError(DioExceptionType.connectionError));

    final detail = detailOf(await repository.getDetail(1));

    expect(detail.genus, 'Seed Pokémon');
    expect(detail.evolution, isEmpty);
  });

  test('fails when the pokemon itself cannot load', () async {
    when(
      () => remote.fetchPokemon(1),
    ).thenThrow(dioError(DioExceptionType.connectionError));

    final result = await repository.getDetail(1);

    expect(result.getLeft().toNullable(), const NetworkFailure());
  });

  test('offline, returns the copy saved on an earlier visit', () async {
    final online = detailOf(await repository.getDetail(1));
    when(
      () => remote.fetchPokemon(1),
    ).thenThrow(dioError(DioExceptionType.connectionError));

    final offline = detailOf(await repository.getDetail(1));

    expect(offline, online);
  });
}
