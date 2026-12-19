import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pokedex/core/error/failures.dart';
import 'package:pokedex/features/dashboard/data/datasources/dashboard_remote_data_source.dart';
import 'package:pokedex/features/dashboard/data/repositories/dashboard_repository_impl.dart';
import 'package:pokedex/features/dashboard/domain/entities/team_stats.dart';
import 'package:pokedex/features/dashboard/domain/entities/type_count.dart';
import 'package:pokedex/features/pokemon_detail/domain/entities/pokemon_detail.dart';
import 'package:pokedex/features/pokemon_detail/domain/repositories/pokemon_detail_repository.dart';

class _MockRemote extends Mock implements DashboardRemoteDataSource {}

class _MockDetails extends Mock implements PokemonDetailRepository {}

PokemonDetail _withHp(int id, int hp) => PokemonDetail(
  id: id,
  name: 'pokemon-$id',
  imageUrl: '',
  types: const ['normal'],
  heightMeters: 1,
  weightKg: 1,
  stats: [PokemonStat(name: 'hp', baseStat: hp)],
  abilities: const [],
  evolution: const [],
);

void main() {
  late _MockRemote remote;
  late _MockDetails details;
  late DashboardRepositoryImpl repository;

  setUp(() {
    remote = _MockRemote();
    details = _MockDetails();
    repository = DashboardRepositoryImpl(remote, details);
  });

  group('getTypeCounts', () {
    test('loads all 18 types, most common first, then reuses them', () async {
      when(() => remote.fetchTypeSize(any())).thenAnswer((_) async => 10);
      when(() => remote.fetchTypeSize('water')).thenAnswer((_) async => 150);

      final first = await repository.getTypeCounts();
      final second = await repository.getTypeCounts();

      final counts = first.getOrElse((_) => throw StateError('Left'));
      expect(counts, hasLength(18));
      expect(counts.first, const TypeCount(type: 'water', count: 150));
      expect(second, first);
      verify(() => remote.fetchTypeSize(any())).called(18);
    });

    test('a network error becomes NetworkFailure', () async {
      when(() => remote.fetchTypeSize(any())).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: 'type'),
          type: DioExceptionType.connectionError,
        ),
      );

      final result = await repository.getTypeCounts();

      expect(result, const Left<Failure, List<TypeCount>>(NetworkFailure()));
    });
  });

  group('getTeamStats', () {
    test('no favorites means empty stats, with no requests', () async {
      final result = await repository.getTeamStats(const []);

      expect(result, const Right<Failure, TeamStats>(TeamStats()));
      verifyNever(() => details.getDetail(any()));
    });

    test('leaves out a favorite that fails to load', () async {
      when(
        () => details.getDetail(1),
      ).thenAnswer((_) async => Right(_withHp(1, 40)));
      when(
        () => details.getDetail(2),
      ).thenAnswer((_) async => Right(_withHp(2, 60)));
      when(
        () => details.getDetail(3),
      ).thenAnswer((_) async => const Left(NetworkFailure()));

      final result = await repository.getTeamStats(const [1, 2, 3]);

      expect(
        result,
        const Right<Failure, TeamStats>(
          TeamStats(averages: {'hp': 50}, pokemonCount: 2),
        ),
      );
    });

    test('fails when no favorite can be loaded', () async {
      when(
        () => details.getDetail(any()),
      ).thenAnswer((_) async => const Left(NetworkFailure()));

      final result = await repository.getTeamStats(const [1, 2]);

      expect(result, const Left<Failure, TeamStats>(NetworkFailure()));
    });
  });
}
