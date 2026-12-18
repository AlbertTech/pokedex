import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:pokedex/core/router/app_routes.dart';
import 'package:pokedex/features/pokemon_detail/domain/entities/pokemon_detail.dart';

class EvolutionChainView extends StatelessWidget {
  const EvolutionChainView({
    required this.stages,
    required this.currentId,
    super.key,
  });

  final List<EvolutionStage> stages;
  final int currentId;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        for (final stage in stages)
          _StageCard(stage: stage, isCurrent: stage.id == currentId),
      ],
    );
  }
}

class _StageCard extends StatelessWidget {
  const _StageCard({required this.stage, required this.isCurrent});

  final EvolutionStage stage;
  final bool isCurrent;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: isCurrent
          ? null
          : () => context.push(AppRoutes.pokemonDetail(stage.id)),
      child: Container(
        width: 96,
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isCurrent ? colors.primary : colors.outlineVariant,
            width: isCurrent ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            CachedNetworkImage(
              imageUrl: stage.imageUrl,
              height: 64,
              memCacheWidth: 200,
              errorWidget: (_, _, _) => const Icon(Icons.catching_pokemon),
            ),
            const SizedBox(height: 4),
            Text(
              stage.displayName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            if (stage.minLevel != null)
              Text('Lv. ${stage.minLevel}', style: textTheme.labelSmall),
          ],
        ),
      ),
    );
  }
}
