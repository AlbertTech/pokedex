part of 'dashboard_cubit.dart';

enum DashboardSectionStatus { loading, ready, failure }

class DashboardState extends Equatable {
  const DashboardState({
    this.typeCountsStatus = DashboardSectionStatus.loading,
    this.typeCounts = const [],
    this.typeCountsFailure,
    this.teamIds = const [],
    this.teamStatus = DashboardSectionStatus.ready,
    this.teamStats = const TeamStats(),
  });

  // Each chart loads on its own, so one failing doesn't hide the other.
  final DashboardSectionStatus typeCountsStatus;
  final List<TypeCount> typeCounts;
  final Failure? typeCountsFailure;

  /// The favorites the team stats are for.
  final List<int> teamIds;
  final DashboardSectionStatus teamStatus;
  final TeamStats teamStats;

  DashboardState copyWith({
    DashboardSectionStatus? typeCountsStatus,
    List<TypeCount>? typeCounts,
    Failure? typeCountsFailure,
    List<int>? teamIds,
    DashboardSectionStatus? teamStatus,
    TeamStats? teamStats,
  }) {
    return DashboardState(
      typeCountsStatus: typeCountsStatus ?? this.typeCountsStatus,
      typeCounts: typeCounts ?? this.typeCounts,
      typeCountsFailure: typeCountsFailure ?? this.typeCountsFailure,
      teamIds: teamIds ?? this.teamIds,
      teamStatus: teamStatus ?? this.teamStatus,
      teamStats: teamStats ?? this.teamStats,
    );
  }

  @override
  List<Object?> get props => [
    typeCountsStatus,
    typeCounts,
    typeCountsFailure,
    teamIds,
    teamStatus,
    teamStats,
  ];
}
