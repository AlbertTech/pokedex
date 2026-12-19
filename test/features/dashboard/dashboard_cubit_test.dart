import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pokedex/core/error/failures.dart';
import 'package:pokedex/features/dashboard/domain/entities/team_stats.dart';
import 'package:pokedex/features/dashboard/domain/entities/type_count.dart';
import 'package:pokedex/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:pokedex/features/dashboard/presentation/cubit/dashboard_cubit.dart';

class _MockRepository extends Mock implements DashboardRepository {}

void main() {
  late _MockRepository repository;

  const counts = [TypeCount(type: 'water', count: 150)];
  const stats = TeamStats(averages: {'hp': 50}, pokemonCount: 1);

  setUp(() => repository = _MockRepository());

  blocTest<DashboardCubit, DashboardState>(
    'loads the type counts',
    setUp: () => when(
      () => repository.getTypeCounts(),
    ).thenAnswer((_) async => const Right(counts)),
    build: () => DashboardCubit(repository),
    act: (cubit) => cubit.loadTypeCounts(),
    expect: () => const [
      // The first emit always goes out, even when equal to the initial state.
      DashboardState(),
      DashboardState(
        typeCountsStatus: DashboardSectionStatus.ready,
        typeCounts: counts,
      ),
    ],
  );

  blocTest<DashboardCubit, DashboardState>(
    'shows a failure for the type counts only',
    setUp: () => when(
      () => repository.getTypeCounts(),
    ).thenAnswer((_) async => const Left(NetworkFailure())),
    build: () => DashboardCubit(repository),
    act: (cubit) => cubit.loadTypeCounts(),
    expect: () => const [
      // The first emit always goes out, even when equal to the initial state.
      DashboardState(),
      DashboardState(
        typeCountsStatus: DashboardSectionStatus.failure,
        typeCountsFailure: NetworkFailure(),
      ),
    ],
  );

  blocTest<DashboardCubit, DashboardState>(
    'loads the team stats for the given favorites',
    setUp: () => when(
      () => repository.getTeamStats(const [25]),
    ).thenAnswer((_) async => const Right(stats)),
    build: () => DashboardCubit(repository),
    act: (cubit) => cubit.loadTeamStats(const [25]),
    expect: () => const [
      DashboardState(teamIds: [25], teamStatus: DashboardSectionStatus.loading),
      DashboardState(teamIds: [25], teamStats: stats),
    ],
  );

  blocTest<DashboardCubit, DashboardState>(
    'drops team stats that finish after the favorites changed again',
    setUp: () {
      when(() => repository.getTeamStats(const [25])).thenAnswer(
        (_) => Future.delayed(
          const Duration(milliseconds: 50),
          () => const Right<Failure, TeamStats>(stats),
        ),
      );
      when(
        () => repository.getTeamStats(const [25, 6]),
      ).thenAnswer((_) async => const Right(TeamStats()));
    },
    build: () => DashboardCubit(repository),
    act: (cubit) async {
      unawaited(cubit.loadTeamStats(const [25]));
      await cubit.loadTeamStats(const [25, 6]);
    },
    wait: const Duration(milliseconds: 100),
    expect: () => const [
      DashboardState(teamIds: [25], teamStatus: DashboardSectionStatus.loading),
      DashboardState(
        teamIds: [25, 6],
        teamStatus: DashboardSectionStatus.loading,
      ),
      DashboardState(teamIds: [25, 6]),
    ],
  );
}
