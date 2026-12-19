import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pokedex/core/error/failures.dart';
import 'package:pokedex/features/dashboard/domain/entities/team_stats.dart';
import 'package:pokedex/features/dashboard/domain/entities/type_count.dart';
import 'package:pokedex/features/dashboard/domain/repositories/dashboard_repository.dart';

part 'dashboard_state.dart';

class DashboardCubit extends Cubit<DashboardState> {
  DashboardCubit(this._repository) : super(const DashboardState());

  final DashboardRepository _repository;

  Future<void> loadTypeCounts() async {
    emit(state.copyWith(typeCountsStatus: DashboardSectionStatus.loading));
    final result = await _repository.getTypeCounts();
    if (isClosed) return;

    result.fold(
      (failure) => emit(
        state.copyWith(
          typeCountsStatus: DashboardSectionStatus.failure,
          typeCountsFailure: failure,
        ),
      ),
      (counts) => emit(
        state.copyWith(
          typeCountsStatus: DashboardSectionStatus.ready,
          typeCounts: counts,
        ),
      ),
    );
  }

  /// Called with the favorites' ids, again each time they change.
  Future<void> loadTeamStats(List<int> ids) async {
    emit(
      state.copyWith(teamIds: ids, teamStatus: DashboardSectionStatus.loading),
    );
    final result = await _repository.getTeamStats(ids);

    // The favorites changed while this was loading; the newer call will
    // show its own result, so this one is dropped.
    if (isClosed || !listEquals(state.teamIds, ids)) return;

    result.fold(
      (_) => emit(state.copyWith(teamStatus: DashboardSectionStatus.failure)),
      (stats) => emit(
        state.copyWith(
          teamStatus: DashboardSectionStatus.ready,
          teamStats: stats,
        ),
      ),
    );
  }
}
