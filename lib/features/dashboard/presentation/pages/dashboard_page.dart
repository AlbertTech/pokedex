import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pokedex/core/constants/pokemon_types.dart';
import 'package:pokedex/core/di/service_locator.dart';
import 'package:pokedex/features/dashboard/domain/team_math.dart';
import 'package:pokedex/features/dashboard/presentation/cubit/dashboard_cubit.dart';
import 'package:pokedex/features/dashboard/presentation/widgets/dashboard_section.dart';
import 'package:pokedex/features/dashboard/presentation/widgets/team_radar_chart.dart';
import 'package:pokedex/features/dashboard/presentation/widgets/type_bar_chart.dart';
import 'package:pokedex/features/dashboard/presentation/widgets/type_pie_chart.dart';
import 'package:pokedex/features/favorites/presentation/cubit/favorites_cubit.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  static List<int> _ids(FavoritesState state) =>
      state.items.map((pokemon) => pokemon.id).toList();

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => sl<DashboardCubit>()
        ..loadTypeCounts()
        ..loadTeamStats(_ids(context.read<FavoritesCubit>().state)),
      // The team chart follows the favorites as they change.
      child: BlocListener<FavoritesCubit, FavoritesState>(
        listenWhen: (previous, current) =>
            !listEquals(_ids(previous), _ids(current)),
        listener: (context, state) =>
            context.read<DashboardCubit>().loadTeamStats(_ids(state)),
        child: const _DashboardView(),
      ),
    );
  }
}

class _DashboardView extends StatelessWidget {
  const _DashboardView();

  @override
  Widget build(BuildContext context) {
    final favorites = context.select(
      (FavoritesCubit cubit) => cubit.state.items,
    );
    final state = context.watch<DashboardCubit>().state;
    final teamTypes = countTypes(favorites);

    return Scaffold(
      appBar: AppBar(title: const Text('Dashboard')),
      body: RefreshIndicator(
        onRefresh: () => context.read<DashboardCubit>().loadTypeCounts(),
        child: ListView(
          padding: const EdgeInsets.all(12),
          children: [
            Row(
              children: [
                Expanded(
                  child: _StatTile(
                    value: '${favorites.length}',
                    label: 'Favorites',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatTile(
                    value: '${teamTypes.length}/${PokemonTypes.all.length}',
                    label: 'Types covered',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            DashboardSection(
              title: 'Your team by type',
              subtitle: 'A dual-type Pokémon counts once for each type.',
              child: favorites.isEmpty
                  ? const SectionMessage(
                      'Tap the heart on a Pokémon to add it to your team.',
                    )
                  : TypePieChart(counts: teamTypes),
            ),
            const SizedBox(height: 12),
            DashboardSection(
              title: "Your team's average stats",
              child: _TeamStatsBody(
                state: state,
                hasFavorites: favorites.isNotEmpty,
              ),
            ),
            const SizedBox(height: 12),
            DashboardSection(
              title: 'All Pokémon by type',
              subtitle: 'Alternate forms included. Tap a bar for the count.',
              child: _TypeCountsBody(state: state),
            ),
          ],
        ),
      ),
    );
  }
}

class _TeamStatsBody extends StatelessWidget {
  const _TeamStatsBody({required this.state, required this.hasFavorites});

  final DashboardState state;
  final bool hasFavorites;

  @override
  Widget build(BuildContext context) {
    if (!hasFavorites) {
      return const SectionMessage('Add favorites to see their stats here.');
    }
    return switch (state.teamStatus) {
      DashboardSectionStatus.loading => const _Loading(),
      DashboardSectionStatus.failure => SectionMessage(
        "Couldn't load your team's stats.",
        onRetry: () =>
            context.read<DashboardCubit>().loadTeamStats(state.teamIds),
      ),
      DashboardSectionStatus.ready when state.teamStats.isEmpty =>
        const SectionMessage('Add favorites to see their stats here.'),
      DashboardSectionStatus.ready => TeamRadarChart(stats: state.teamStats),
    };
  }
}

class _TypeCountsBody extends StatelessWidget {
  const _TypeCountsBody({required this.state});

  final DashboardState state;

  @override
  Widget build(BuildContext context) {
    return switch (state.typeCountsStatus) {
      DashboardSectionStatus.loading => const _Loading(),
      DashboardSectionStatus.failure => SectionMessage(
        state.typeCountsFailure?.message ?? "Couldn't load the type counts.",
        onRetry: () => context.read<DashboardCubit>().loadTypeCounts(),
      ),
      DashboardSectionStatus.ready when state.typeCounts.isEmpty =>
        const SectionMessage('No data yet.'),
      DashboardSectionStatus.ready => TypeBarChart(counts: state.typeCounts),
    };
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          children: [
            Text(
              value,
              style: theme.textTheme.headlineMedium?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(label, style: theme.textTheme.labelLarge),
          ],
        ),
      ),
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(24),
      child: Center(child: CircularProgressIndicator()),
    );
  }
}
