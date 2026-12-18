import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pokedex/core/error/failures.dart';
import 'package:pokedex/features/pokemon_list/domain/entities/pokemon_page.dart';
import 'package:pokedex/features/pokemon_list/domain/entities/pokemon_summary.dart';
import 'package:pokedex/features/pokemon_list/domain/usecases/get_pokemon_page.dart';
import 'package:pokedex/features/pokemon_list/presentation/bloc/pokemon_list_bloc.dart';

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

  void stubPage(int offset, Either<Failure, PokemonPage> result) {
    when(
      () => getPokemonPage(
        offset: offset,
        limit: any(named: 'limit'),
      ),
    ).thenAnswer((_) async => result);
  }

  setUp(() => getPokemonPage = _MockGetPokemonPage());

  PokemonListBloc build() => PokemonListBloc(getPokemonPage);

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
        ),
      ),
    );

    blocTest<PokemonListBloc, PokemonListState>(
      'drops extra requests while one is running',
      // A slow request, like a real network call, so the extra
      // events arrive while the first one is still running.
      setUp: () =>
          when(
            () => getPokemonPage(offset: 1, limit: any(named: 'limit')),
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
}
