import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:pokedex/core/theme/pokemon_type_colors.dart';
import 'package:pokedex/core/utils/string_extensions.dart';
import 'package:pokedex/features/dashboard/domain/entities/type_count.dart';

/// Donut chart of the team's types, with a legend beside it.
class TypePieChart extends StatelessWidget {
  const TypePieChart({required this.counts, super.key});

  final List<TypeCount> counts;

  @override
  Widget build(BuildContext context) {
    final total = counts.fold<int>(0, (sum, item) => sum + item.count);

    return Row(
      children: [
        SizedBox.square(
          dimension: 140,
          child: PieChart(
            PieChartData(
              sectionsSpace: 2,
              centerSpaceRadius: 30,
              sections: [
                for (final item in counts)
                  PieChartSectionData(
                    value: item.count.toDouble(),
                    color: PokemonTypeColors.of(item.type),
                    radius: 38,
                    // Labels on very thin slices would overlap.
                    title: item.count / total >= 0.08 ? '${item.count}' : '',
                    titleStyle: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Wrap(
            spacing: 12,
            runSpacing: 6,
            children: [
              for (final item in counts)
                _LegendItem(
                  color: PokemonTypeColors.of(item.type),
                  label: '${item.type.capitalized} ${item.count}',
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          child: const SizedBox.square(dimension: 10),
        ),
        const SizedBox(width: 6),
        Text(label, style: Theme.of(context).textTheme.labelMedium),
      ],
    );
  }
}
