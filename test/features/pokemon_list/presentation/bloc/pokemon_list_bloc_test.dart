import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pokedex/core/error/failures.dart';
import 'package:pokedex/features/pokemon_list/domain/entities/pokemon_filter.dart';
import 'package:pokedex/features/pokemon_list/domain/entities/pokemon_page.dart';
import 'package:pokedex/features/pokemon_list/domain/usecases/get_pokemon_page.dart';
import 'package:pokedex/features/pokemon_list/presentation/bloc/pokemon_list_bloc.dart';
import 'package:pokedex/shared/domain/pokemon_summary.dart';

class _MockGetPokemonPage extends Mock implements GetPokemonPage {}

void main() {
  late _MockGetPokemonPage getPokemonPage;

  const bulbasaur = PokemonSummary(
    id: 1,
    name: 'bulbasaur',
    types: ['grass', 'poison'],
    imageUrl: 'https://example.com/1.png',
  );
  const ivysaur = PokemonSummary(
    id: 2,
    name: 'ivysaur',
    types: ['grass', 'poison'],
    imageUrl: 'https://example.com/2.png',
  );
  const charmander = PokemonSummary(
    id: 4,
    name: 'charmander',
    types: ['fire'],
    imageUrl: 'https://example.com/4.png',
  );

  void stubPage(int offset, Either<Failure, PokemonPage> result) {
    when(
      () => getPokemonPage(
        offset: offset,
        limit: any(named: 'limit'),
        filter: any(named: 'filter'),
      ),
    ).thenAnswer((_) async => result);
  }

  setUpAll(() => registerFallbackValue(const PokemonFilter()));
  setUp(() => getPokemonPage = _MockGetPokemonPage());

  // A short debounce keeps the tests fast.
  PokemonListBloc build() => PokemonListBloc(
    getPokemonPage,
    searchDebounce: const Duration(milliseconds: 20),
  );

  test('initial state is empty and not loading', () {
    expect(build().state, const PokemonListState());
  });

  group('PokemonListStarted', () {
    blocTest<PokemonListBloc, PokemonListState>(
      'emits loading then the first page',
      setUp: () => stubPage(
        0,
        const Right(PokemonPage(items: [bulbasaur], hasMore: true)),
      ),
      build: build,
      act: (bloc) => bloc.add(const PokemonListStarted()),
      expect: () => const [
        PokemonListState(status: PokemonListStatus.loading),
        PokemonListState(status: PokemonListStatus.success, items: [bulbasaur]),
      ],
    );

    blocTest<PokemonListBloc, PokemonListState>(
      'emits loading then failure',
      setUp: () => stubPage(0, const Left(NetworkFailure())),
      build: build,
      act: (bloc) => bloc.add(const PokemonListStarted()),
      expect: () => const [
        PokemonListState(status: PokemonListStatus.loading),
        PokemonListState(
          status: PokemonListStatus.failure,
          failure: NetworkFailure(),
        ),
      ],
    );
  });

  group('offline', () {
    blocTest<PokemonListBloc, PokemonListState>(
      'marks the state offline when the page came from the device',
      setUp: () => stubPage(
        0,
        const Right(
          PokemonPage(items: [bulbasaur], hasMore: false, fromCache: true),
        ),
      ),
      build: build,
      act: (bloc) => bloc.add(const PokemonListStarted()),
      expect: () => const [
        PokemonListState(status: PokemonListStatus.loading),
        PokemonListState(
          status: PokemonListStatus.success,
          items: [bulbasaur],
          hasMore: false,
          isOffline: true,
        ),
      ],
    );
  });

  group('PokemonListNextPageRequested', () {
    blocTest<PokemonListBloc, PokemonListState>(
      'appends the next page using the current item count as offset',
      setUp: () => stubPage(
        1,
        const Right(PokemonPage(items: [ivysaur], hasMore: false)),
      ),
      build: build,
      seed: () => const PokemonListState(
        status: PokemonListStatus.success,
        items: [bulbasaur],
      ),
      act: (bloc) => bloc.add(const PokemonListNextPageRequested()),
      expect: () => const [
        PokemonListState(status: PokemonListStatus.loading, items: [bulbasaur]),
        PokemonListState(
          status: PokemonListStatus.success,
          items: [bulbasaur, ivysaur],
          hasMore: false,
        ),
      ],
    );

    blocTest<PokemonListBloc, PokemonListState>(
      'keeps loaded items when the next page fails',
      setUp: () => stubPage(1, const Left(NetworkFailure())),
      build: build,
      seed: () => const PokemonListState(
        status: PokemonListStatus.success,
        items: [bulbasaur],
      ),
      act: (bloc) => bloc.add(const PokemonListNextPageRequested()),
      expect: () => const [
        PokemonListState(status: PokemonListStatus.loading, items: [bulbasaur]),
        PokemonListState(
          status: PokemonListStatus.failure,
          items: [bulbasaur],
          failure: NetworkFailure(),
        ),
      ],
    );

    blocTest<PokemonListBloc, PokemonListState>(
      'does nothing when there are no more pages',
      build: build,
      seed: () => const PokemonListState(
        status: PokemonListStatus.success,
        items: [bulbasaur],
        hasMore: false,
      ),
      act: (bloc) => bloc.add(const PokemonListNextPageRequested()),
      expect: () => const <PokemonListState>[],
      verify: (_) => verifyNever(
        () => getPokemonPage(
          offset: any(named: 'offset'),
          limit: any(named: 'limit'),
          filter: any(named: 'filter'),
        ),
      ),
    );

    blocTest<PokemonListBloc, PokemonListState>(
      'drops extra requests while one is running',
      // A slow request, like a real network call, so the extra
      // events arrive while the first one is still running.
      setUp: () =>
          when(
            () => getPokemonPage(
              offset: 1,
              limit: any(named: 'limit'),
              filter: any(named: 'filter'),
            ),
          ).thenAnswer(
            (_) => Future.delayed(
              const Duration(milliseconds: 50),
              () => const Right(PokemonPage(items: [ivysaur], hasMore: true)),
            ),
          ),
      build: build,
      seed: () => const PokemonListState(
        status: PokemonListStatus.success,
        items: [bulbasaur],
      ),
      act: (bloc) async {
        bloc.add(const PokemonListNextPageRequested());
        await Future<void>.delayed(const Duration(milliseconds: 10));
        bloc
          ..add(const PokemonListNextPageRequested())
          ..add(const PokemonListNextPageRequested());
      },
      wait: const Duration(milliseconds: 100),
      verify: (_) => verify(
        () => getPokemonPage(
          offset: any(named: 'offset'),
          limit: any(named: 'limit'),
          filter: any(named: 'filter'),
        ),
      ).called(1),
    );
  });

  group('PokemonListRefreshed', () {
    blocTest<PokemonListBloc, PokemonListState>(
      'replaces the list with a fresh first page',
      setUp: () => stubPage(
        0,
        const Right(PokemonPage(items: [ivysaur], hasMore: true)),
      ),
      build: build,
      seed: () => const PokemonListState(
        status: PokemonListStatus.success,
        items: [bulbasaur],
      ),
      act: (bloc) => bloc.add(const PokemonListRefreshed()),
      expect: () => const [
        PokemonListState(status: PokemonListStatus.loading, items: [bulbasaur]),
        PokemonListState(status: PokemonListStatus.success, items: [ivysaur]),
      ],
    );
  });

  group('search', () {
    const fire = PokemonFilter(type: 'fire');

    blocTest<PokemonListBloc, PokemonListState>(
      'waits for typing to pause and searches only the last text',
      setUp: () => stubPage(
        0,
        const Right(PokemonPage(items: [charmander], hasMore: false)),
      ),
      build: build,
      act: (bloc) => bloc
        ..add(const PokemonListQueryChanged('c'))
        ..add(const PokemonListQueryChanged('ch'))
        ..add(const PokemonListQueryChanged(' Char ')),
      wait: const Duration(milliseconds: 80),
      expect: () => const [
        PokemonListState(
          status: PokemonListStatus.loading,
          filter: PokemonFilter(query: 'char'),
        ),
        PokemonListState(
          status: PokemonListStatus.success,
          items: [charmander],
          hasMore: false,
          filter: PokemonFilter(query: 'char'),
        ),
      ],
      verify: (_) => verify(
        () => getPokemonPage(
          offset: any(named: 'offset'),
          limit: any(named: 'limit'),
          filter: any(named: 'filter'),
        ),
      ).called(1),
    );

    blocTest<PokemonListBloc, PokemonListState>(
      'a type chip clears the old results and loads that type',
      setUp: () => stubPage(
        0,
        const Right(PokemonPage(items: [charmander], hasMore: false)),
      ),
      build: build,
      seed: () => const PokemonListState(
        status: PokemonListStatus.success,
        items: [bulbasaur],
      ),
      act: (bloc) => bloc.add(const PokemonListTypeSelected('fire')),
      expect: () => const [
        PokemonListState(status: PokemonListStatus.loading, filter: fire),
        PokemonListState(
          status: PokemonListStatus.success,
          items: [charmander],
          hasMore: false,
          filter: fire,
        ),
      ],
    );

    blocTest<PokemonListBloc, PokemonListState>(
      'a type chip keeps the text already typed',
      setUp: () => stubPage(
        0,
        const Right(PokemonPage(items: [charmander], hasMore: false)),
      ),
      build: build,
      seed: () => const PokemonListState(
        status: PokemonListStatus.success,
        filter: PokemonFilter(query: 'char'),
      ),
      act: (bloc) => bloc.add(const PokemonListTypeSelected('fire')),
      verify: (_) => verify(
        () => getPokemonPage(
          offset: 0,
          limit: any(named: 'limit'),
          filter: const PokemonFilter(query: 'char', type: 'fire'),
        ),
      ).called(1),
    );

    blocTest<PokemonListBloc, PokemonListState>(
      'an unchanged search sends no request',
      build: build,
      seed: () => const PokemonListState(
        status: PokemonListStatus.success,
        items: [charmander],
        filter: PokemonFilter(query: 'char'),
      ),
      act: (bloc) => bloc.add(const PokemonListQueryChanged('char ')),
      wait: const Duration(milliseconds: 50),
      expect: () => const <PokemonListState>[],
    );

    blocTest<PokemonListBloc, PokemonListState>(
      'drops a page from the old search that arrives after the new one',
      setUp: () {
        // The old search's next page is slow...
        when(
          () => getPokemonPage(
            offset: 1,
            limit: any(named: 'limit'),
            filter: any(named: 'filter'),
          ),
        ).thenAnswer(
          (_) => Future.delayed(
            const Duration(milliseconds: 50),
            () => const Right(PokemonPage(items: [ivysaur], hasMore: true)),
          ),
        );
        // ...and the new search answers first.
        stubPage(
          0,
          const Right(PokemonPage(items: [charmander], hasMore: false)),
        );
      },
      build: build,
      seed: () => const PokemonListState(
        status: PokemonListStatus.success,
        items: [bulbasaur],
      ),
      act: (bloc) async {
        bloc.add(const PokemonListNextPageRequested());
        await Future<void>.delayed(const Duration(milliseconds: 10));
        bloc.add(const PokemonListTypeSelected('fire'));
      },
      wait: const Duration(milliseconds: 100),
      expect: () => const [
        PokemonListState(status: PokemonListStatus.loading, items: [bulbasaur]),
        PokemonListState(status: PokemonListStatus.loading, filter: fire),
        PokemonListState(
          status: PokemonListStatus.success,
          items: [charmander],
          hasMore: false,
          filter: fire,
        ),
      ],
    );
  });
}
