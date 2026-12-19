import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:pokedex/features/dashboard/domain/entities/team_stats.dart';

/// Radar chart of the team's average base stats.
class TeamRadarChart extends StatelessWidget {
  const TeamRadarChart({required this.stats, super.key});

  final TeamStats stats;

  static const _labels = {
    'hp': 'HP',
    'attack': 'Atk',
    'defense': 'Def',
    'special-attack': 'Sp. Atk',
    'special-defense': 'Sp. Def',
    'speed': 'Speed',
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.primary;
    final grid = BorderSide(color: theme.colorScheme.outlineVariant);
    final names = stats.averages.keys.toList();
    final values = stats.averages.values.toList();

    return AspectRatio(
      aspectRatio: 1.3,
      child: RadarChart(
        RadarChartData(
          radarShape: RadarShape.polygon,
          tickCount: 3,
          ticksTextStyle: const TextStyle(
            color: Colors.transparent,
            fontSize: 1,
          ),
          tickBorderData: grid,
          gridBorderData: grid,
          radarBorderData: grid,
          titleTextStyle: theme.textTheme.labelMedium,
          getTitle: (index, angle) => RadarChartTitle(
            text:
                '${_labels[names[index]] ?? names[index]} '
                '${values[index].round()}',
          ),
          dataSets: [
            // An invisible set of zeros, so the scale starts at 0 instead
            // of at the team's weakest stat.
            RadarDataSet(
              dataEntries: List.filled(
                names.length,
                const RadarEntry(value: 0),
              ),
              fillColor: Colors.transparent,
              borderColor: Colors.transparent,
              entryRadius: 0,
            ),
            RadarDataSet(
              dataEntries: [
                for (final value in values) RadarEntry(value: value),
              ],
              fillColor: color.withValues(alpha: 0.25),
              borderColor: color,
              borderWidth: 2,
              entryRadius: 3,
            ),
          ],
        ),
      ),
    );
  }
}
