import 'package:flutter/material.dart';

const _statLabels = {
  'hp': 'HP',
  'attack': 'Attack',
  'defense': 'Defense',
  'special-attack': 'Sp. Atk',
  'special-defense': 'Sp. Def',
  'speed': 'Speed',
};

class StatBar extends StatelessWidget {
  const StatBar({
    required this.name,
    required this.value,
    required this.color,
    super.key,
  });

  /// The highest base stat any Pokémon has, used as a full bar.
  static const maxStat = 255;

  final String name;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          SizedBox(
            width: 72,
            child: Text(_statLabels[name] ?? name, style: textTheme.labelLarge),
          ),
          SizedBox(
            width: 36,
            child: Text(
              '$value',
              textAlign: TextAlign.right,
              style: textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              // Bars grow from zero when the page opens.
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: value / maxStat),
                duration: const Duration(milliseconds: 700),
                curve: Curves.easeOutCubic,
                builder: (context, fraction, _) => LinearProgressIndicator(
                  value: fraction,
                  minHeight: 8,
                  color: color,
                  backgroundColor: color.withValues(alpha: 0.15),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
