import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';
import 'package:pokedex/core/constants/pokemon_types.dart';
import 'package:pokedex/core/error/dio_error_mapper.dart';
import 'package:pokedex/core/error/failures.dart';
import 'package:pokedex/features/dashboard/data/datasources/dashboard_remote_data_source.dart';
import 'package:pokedex/features/dashboard/domain/entities/team_stats.dart';
import 'package:pokedex/features/dashboard/domain/entities/type_count.dart';
import 'package:pokedex/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:pokedex/features/dashboard/domain/team_math.dart';
import 'package:pokedex/features/pokemon_detail/domain/entities/pokemon_detail.dart';
import 'package:pokedex/features/pokemon_detail/domain/repositories/pokemon_detail_repository.dart';

class DashboardRepositoryImpl implements DashboardRepository {
  DashboardRepositoryImpl(this._remote, this._details);

  final DashboardRemoteDataSource _remote;

  /// Reused so team stats get the detail cache and offline fallback.
  final PokemonDetailRepository _details;

  /// Type sizes only change with a new game, so one load per app run.
  List<TypeCount>? _typeCounts;

  @override
  Future<Either<Failure, List<TypeCount>>> getTypeCounts() async {
    final cached = _typeCounts;
    if (cached != null) return Right(cached);

    try {
      // 18 independent requests: start them all, then wait for all.
      final counts = await Future.wait(
        PokemonTypes.all.map(
          (type) async =>
              TypeCount(type: type, count: await _remote.fetchTypeSize(type)),
        ),
      );
      final sorted = [...counts]..sort((a, b) => b.count.compareTo(a.count));
      return Right(_typeCounts = sorted);
    } on DioException catch (exception) {
      return Left(mapDioException(exception));
    } catch (_) {
      return const Left(UnknownFailure());
    }
  }

  @override
  Future<Either<Failure, TeamStats>> getTeamStats(List<int> ids) async {
    if (ids.isEmpty) return const Right(TeamStats());

    // Every favorite in parallel. One that fails to load is left out
    // rather than failing the whole chart.
    final results = await Future.wait(ids.map(_details.getDetail));
    final team = results
        .map((result) => result.fold<PokemonDetail?>((_) => null, (d) => d))
        .nonNulls
        .toList();

    if (team.isEmpty) {
      return Left(
        results.first.fold<Failure>(
          (failure) => failure,
          (_) => const UnknownFailure(),
        ),
      );
    }
    return Right(calculateTeamStats(team));
  }
}
