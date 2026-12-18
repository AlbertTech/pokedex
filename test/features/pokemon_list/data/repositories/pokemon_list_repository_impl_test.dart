import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pokedex/core/constants/api_constants.dart';
import 'package:pokedex/core/error/failures.dart';
import 'package:pokedex/features/pokemon_list/data/datasources/pokemon_local_data_source.dart';
import 'package:pokedex/features/pokemon_list/data/datasources/pokemon_remote_data_source.dart';
import 'package:pokedex/features/pokemon_list/data/models/pokemon_page_model.dart';
import 'package:pokedex/features/pokemon_list/data/repositories/pokemon_list_repository_impl.dart';
import 'package:pokedex/features/pokemon_list/domain/entities/pokemon_filter.dart';
import 'package:pokedex/features/pokemon_list/domain/entities/pokemon_page.dart';
import 'package:pokedex/shared/domain/pokemon_summary.dart';

import '../../../../helpers/in_memory_json_store.dart';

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
    repository = PokemonListRepositoryImpl(
      remote,
      PokemonListLocalDataSource(InMemoryJsonStore()),
    );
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

  group('with a search filter', () {
    const index = [
      NamedResourceModel(
        name: 'charmander',
        url: 'https://pokeapi.co/api/v2/pokemon/4/',
      ),
      NamedResourceModel(
        name: 'charmeleon',
        url: 'https://pokeapi.co/api/v2/pokemon/5/',
      ),
      NamedResourceModel(
        name: 'pikachu',
        url: 'https://pokeapi.co/api/v2/pokemon/25/',
      ),
    ];

    setUp(() {
      when(() => remote.fetchIndex()).thenAnswer((_) async => index);
      when(() => remote.fetchTypes(any())).thenAnswer((_) async => ['fire']);
    });

    test('pages the matches locally and fetches the name list once', () async {
      const filter = PokemonFilter(query: 'char');

      final first = await repository.getPage(
        offset: 0,
        limit: 1,
        filter: filter,
      );
      final second = await repository.getPage(
        offset: 1,
        limit: 1,
        filter: filter,
      );

      final firstPage = first.getOrElse((_) => throw StateError('Left'));
      final secondPage = second.getOrElse((_) => throw StateError('Left'));
      expect(firstPage.items.single.name, 'charmander');
      expect(firstPage.hasMore, isTrue);
      expect(secondPage.items.single.name, 'charmeleon');
      expect(secondPage.hasMore, isFalse);
      verify(() => remote.fetchIndex()).called(1);
      verifyNever(
        () => remote.fetchPage(
          offset: any(named: 'offset'),
          limit: any(named: 'limit'),
        ),
      );
    });

    test('filters by type and caches the type list', () async {
      when(
        () => remote.fetchTypeMemberIds('electric'),
      ).thenAnswer((_) async => {25, 26});
      const filter = PokemonFilter(type: 'electric');

      await repository.getPage(offset: 0, limit: 20, filter: filter);
      final result = await repository.getPage(
        offset: 0,
        limit: 20,
        filter: filter,
      );

      final page = result.getOrElse((_) => throw StateError('Left'));
      expect(page.items.map((item) => item.name), ['pikachu']);
      verify(() => remote.fetchTypeMemberIds('electric')).called(1);
    });

    test('a network error on the name list becomes NetworkFailure', () async {
      when(
        () => remote.fetchIndex(),
      ).thenThrow(dioError(DioExceptionType.connectionError));

      final result = await repository.getPage(
        offset: 0,
        limit: 20,
        filter: const PokemonFilter(query: 'pika'),
      );

      expect(result, const Left<Failure, PokemonPage>(NetworkFailure()));
    });
  });

  group('offline', () {
    setUp(() {
      when(() => remote.fetchTypes(1)).thenAnswer((_) async => ['grass']);
      when(() => remote.fetchTypes(4)).thenAnswer((_) async => ['fire']);
    });

    void goOffline() => when(
      () => remote.fetchPage(
        offset: any(named: 'offset'),
        limit: any(named: 'limit'),
      ),
    ).thenThrow(dioError(DioExceptionType.connectionError));

    test('serves the Pokemon saved on an earlier visit', () async {
      final online = await repository.getPage(offset: 0, limit: 2);
      goOffline();

      final offline = await repository.getPage(offset: 0, limit: 2);

      final onlinePage = online.getOrElse((_) => throw StateError('Left'));
      final offlinePage = offline.getOrElse((_) => throw StateError('Left'));
      expect(onlinePage.fromCache, isFalse);
      expect(offlinePage.fromCache, isTrue);
      expect(offlinePage.items, onlinePage.items);
      expect(offlinePage.hasMore, isFalse);
    });

    test('past the end of what was saved, returns the failure', () async {
      await repository.getPage(offset: 0, limit: 2);
      goOffline();

      final result = await repository.getPage(offset: 2, limit: 2);

      expect(result, const Left<Failure, PokemonPage>(NetworkFailure()));
    });
  });
}
