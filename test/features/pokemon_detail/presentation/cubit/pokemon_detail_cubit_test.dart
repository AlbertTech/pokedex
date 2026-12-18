import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pokedex/core/error/failures.dart';
import 'package:pokedex/features/pokemon_detail/domain/entities/pokemon_detail.dart';
import 'package:pokedex/features/pokemon_detail/domain/usecases/get_pokemon_detail.dart';
import 'package:pokedex/features/pokemon_detail/presentation/cubit/pokemon_detail_cubit.dart';

class _MockGetPokemonDetail extends Mock implements GetPokemonDetail {}

void main() {
  late _MockGetPokemonDetail getDetail;

  const detail = PokemonDetail(
    id: 25,
    name: 'pikachu',
    imageUrl: 'https://example.com/25.png',
    types: ['electric'],
    heightMeters: 0.4,
    weightKg: 6,
    stats: [PokemonStat(name: 'speed', baseStat: 90)],
    abilities: ['static'],
    evolution: [],
  );

  setUp(() => getDetail = _MockGetPokemonDetail());

  test('starts in the loading state', () {
    expect(PokemonDetailCubit(getDetail).state, const PokemonDetailLoading());
  });

  blocTest<PokemonDetailCubit, PokemonDetailState>(
    'emits loaded with the detail',
    setUp: () =>
        when(() => getDetail(25)).thenAnswer((_) async => const Right(detail)),
    build: () => PokemonDetailCubit(getDetail),
    act: (cubit) => cubit.load(25),
    expect: () => const [PokemonDetailLoading(), PokemonDetailLoaded(detail)],
  );

  blocTest<PokemonDetailCubit, PokemonDetailState>(
    'emits error with the failure',
    setUp: () => when(
      () => getDetail(25),
    ).thenAnswer((_) async => const Left(NetworkFailure())),
    build: () => PokemonDetailCubit(getDetail),
    act: (cubit) => cubit.load(25),
    expect: () => const [
      PokemonDetailLoading(),
      PokemonDetailError(NetworkFailure()),
    ],
  );
}
