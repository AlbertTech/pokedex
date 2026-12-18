import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:pokedex/core/theme/pokemon_type_colors.dart';
import 'package:pokedex/core/widgets/type_chip.dart';
import 'package:pokedex/features/pokemon_list/domain/entities/pokemon_summary.dart';

class PokemonCard extends StatelessWidget {
  const PokemonCard({required this.pokemon, this.onTap, super.key});

  final PokemonSummary pokemon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tint = PokemonTypeColors.of(pokemon.types.firstOrNull);

    return Card(
      clipBehavior: Clip.antiAlias,
      color: Color.alphaBlend(
        tint.withValues(alpha: 0.18),
        theme.colorScheme.surfaceContainerLow,
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(pokemon.displayNumber, style: theme.textTheme.labelMedium),
              Expanded(
                child: Center(
                  // Same tag as the detail page: Flutter animates the image
                  // from the card to the detail header.
                  child: Hero(
                    tag: 'pokemon-artwork-${pokemon.id}',
                    child: CachedNetworkImage(
                      imageUrl: pokemon.imageUrl,
                      fit: BoxFit.contain,
                      // Decode at card size, not the 475px source.
                      memCacheWidth: 300,
                      placeholder: (_, _) => const SizedBox.shrink(),
                      errorWidget: (_, _, _) =>
                          const Icon(Icons.catching_pokemon, size: 48),
                    ),
                  ),
                ),
              ),
              Text(
                pokemon.displayName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Wrap(
                spacing: 4,
                runSpacing: 4,
                children: [
                  for (final type in pokemon.types) TypeChip(type: type),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
