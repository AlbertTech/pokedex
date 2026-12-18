import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pokedex/core/constants/api_constants.dart';
import 'package:pokedex/core/error/failures.dart';
import 'package:pokedex/features/pokemon_list/data/datasources/pokemon_remote_data_source.dart';
import 'package:pokedex/features/pokemon_list/data/models/pokemon_page_model.dart';
import 'package:pokedex/features/pokemon_list/data/repositories/pokemon_list_repository_impl.dart';
import 'package:pokedex/features/pokemon_list/domain/entities/pokemon_page.dart';
import 'package:pokedex/features/pokemon_list/domain/entities/pokemon_summary.dart';

class _MockRemote extends Mock implements PokemonRemoteDataSource {}

void main() {
  late _MockRemote remote;
  late PokemonListRepositoryImpl repository;

  const pageModel = PokemonPageModel(
    count: 1302,
    next: 'https://pokeapi.co/api/v2/pokemon?offset=2&limit=2',
    results: [
      NamedResourceModel(
        name: 'bulbasaur',
        url: 'https://pokeapi.co/api/v2/pokemon/1/',
      ),
      NamedResourceModel(
        name: 'charmander',
        url: 'https://pokeapi.co/api/v2/pokemon/4/',
      ),
    ],
  );

  DioException dioError(DioExceptionType type) => DioException(
    requestOptions: RequestOptions(path: 'pokemon'),
    type: type,
  );

  setUp(() {
    remote = _MockRemote();
    repository = PokemonListRepositoryImpl(remote);
    when(
      () => remote.fetchPage(offset: 0, limit: 2),
    ).thenAnswer((_) async => pageModel);
  });

  test('combines the page with each Pokemon\'s types', () async {
    when(
      () => remote.fetchTypes(1),
    ).thenAnswer((_) async => ['grass', 'poison']);
    when(() => remote.fetchTypes(4)).thenAnswer((_) async => ['fire']);

    final result = await repository.getPage(offset: 0, limit: 2);

    expect(
      result,
      Right<Failure, PokemonPage>(
        PokemonPage(
          items: [
            PokemonSummary(
              id: 1,
              name: 'bulbasaur',
              types: const ['grass', 'poison'],
              imageUrl: ApiConstants.artworkUrl(1),
            ),
            PokemonSummary(
              id: 4,
              name: 'charmander',
              types: const ['fire'],
              imageUrl: ApiConstants.artworkUrl(4),
            ),
          ],
          hasMore: true,
        ),
      ),
    );
  });

  test('a failed type lookup gives empty types, not a failed page', () async {
    when(
      () => remote.fetchTypes(1),
    ).thenThrow(dioError(DioExceptionType.badResponse));
    when(() => remote.fetchTypes(4)).thenAnswer((_) async => ['fire']);

    final result = await repository.getPage(offset: 0, limit: 2);

    final items = result.getOrElse((_) => throw StateError('expected Right'));
    expect(items.items.first.types, isEmpty);
    expect(items.items.last.types, ['fire']);
  });

  test('a network error on the page becomes NetworkFailure', () async {
    when(
      () => remote.fetchPage(offset: 0, limit: 2),
    ).thenThrow(dioError(DioExceptionType.connectionError));

    final result = await repository.getPage(offset: 0, limit: 2);

    expect(result, const Left<Failure, PokemonPage>(NetworkFailure()));
  });

  test('hasMore is false when there is no next page', () async {
    when(() => remote.fetchPage(offset: 0, limit: 2)).thenAnswer(
      (_) async => const PokemonPageModel(count: 0, next: null, results: []),
    );

    final result = await repository.getPage(offset: 0, limit: 2);

    expect(
      result,
      const Right<Failure, PokemonPage>(PokemonPage(items: [], hasMore: false)),
    );
  });
}
