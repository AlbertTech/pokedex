import 'package:fpdart/fpdart.dart';
import 'package:pokedex/core/error/failures.dart';
import 'package:pokedex/features/dashboard/domain/entities/team_stats.dart';
import 'package:pokedex/features/dashboard/domain/entities/type_count.dart';

abstract interface class DashboardRepository {
  /// How many Pokemon have each type, most common first.
  Future<Either<Failure, List<TypeCount>>> getTypeCounts();

  /// Average base stats of the Pokemon with these ids.
  Future<Either<Failure, TeamStats>> getTeamStats(List<int> ids);
}
