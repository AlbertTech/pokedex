import 'package:flutter/material.dart';
import 'package:pokedex/core/theme/pokemon_type_colors.dart';
import 'package:pokedex/core/utils/string_extensions.dart';

class TypeChip extends StatelessWidget {
  const TypeChip({required this.type, this.large = false, super.key});

  final String type;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: PokemonTypeColors.of(type),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: large ? 12 : 8,
          vertical: large ? 4 : 2,
        ),
        child: Text(
          type.capitalized,
          style: (large ? textTheme.labelLarge : textTheme.labelSmall)
              ?.copyWith(color: Colors.white, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
