import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pokedex/core/constants/api_constants.dart';
import 'package:pokedex/core/di/service_locator.dart';
import 'package:pokedex/core/theme/pokemon_type_colors.dart';
import 'package:pokedex/core/utils/string_extensions.dart';
import 'package:pokedex/core/widgets/empty_view.dart';
import 'package:pokedex/core/widgets/error_view.dart';
import 'package:pokedex/core/widgets/type_chip.dart';
import 'package:pokedex/features/favorites/presentation/widgets/favorite_button.dart';
import 'package:pokedex/features/pokemon_detail/domain/entities/pokemon_detail.dart';
import 'package:pokedex/features/pokemon_detail/presentation/cubit/pokemon_detail_cubit.dart';
import 'package:pokedex/features/pokemon_detail/presentation/widgets/evolution_chain_view.dart';
import 'package:pokedex/features/pokemon_detail/presentation/widgets/stat_bar.dart';
import 'package:pokedex/shared/domain/pokemon_summary.dart';

class PokemonDetailPage extends StatelessWidget {
  const PokemonDetailPage({
    required this.id,
    this.previewName,
    this.previewImageUrl,
    super.key,
  });

  /// Null when the URL had no valid id (e.g. a broken deep link).
  final int? id;

  /// Shown straight away while the full detail loads.
  final String? previewName;
  final String? previewImageUrl;

  @override
  Widget build(BuildContext context) {
    final id = this.id;
    if (id == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyView(message: "This Pokémon doesn't exist."),
      );
    }
    return BlocProvider(
      create: (_) => sl<PokemonDetailCubit>()..load(id),
      child: _PokemonDetailView(
        id: id,
        previewName: previewName,
        imageUrl: previewImageUrl ?? ApiConstants.artworkUrl(id),
      ),
    );
  }
}

class _PokemonDetailView extends StatelessWidget {
  const _PokemonDetailView({
    required this.id,
    required this.previewName,
    required this.imageUrl,
  });

  final int id;
  final String? previewName;
  final String imageUrl;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PokemonDetailCubit, PokemonDetailState>(
      builder: (context, state) {
        final detail = switch (state) {
          PokemonDetailLoaded(:final detail) => detail,
          _ => null,
        };
        final headerColor = detail == null
            ? Theme.of(context).colorScheme.primary
            : PokemonTypeColors.of(detail.types.firstOrNull);

        return Scaffold(
          body: CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 300,
                pinned: true,
                backgroundColor: headerColor,
                foregroundColor: Colors.white,
                title: Text(detail?.displayName ?? previewName ?? ''),
                actions: [
                  if (detail != null)
                    FavoriteButton(pokemon: _summaryOf(detail)),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: _Header(
                    id: id,
                    imageUrl: imageUrl,
                    color: headerColor,
                    types: detail?.types ?? const [],
                  ),
                ),
              ),
              switch (state) {
                PokemonDetailLoading() => const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(child: CircularProgressIndicator()),
                ),
                PokemonDetailError(:final failure) => SliverFillRemaining(
                  hasScrollBody: false,
                  child: ErrorView(
                    message: failure.message,
                    onRetry: () => context.read<PokemonDetailCubit>().load(id),
                  ),
                ),
                PokemonDetailLoaded(:final detail) => SliverToBoxAdapter(
                  child: _DetailBody(detail: detail, color: headerColor),
                ),
              },
            ],
          ),
        );
      },
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.id,
    required this.imageUrl,
    required this.color,
    required this.types,
  });

  final int id;
  final String imageUrl;
  final Color color;
  final List<String> types;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [color, color.withValues(alpha: 0.75)],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 56, 16, 16),
          child: Column(
            children: [
              Expanded(
                child: Hero(
                  tag: 'pokemon-artwork-$id',
                  child: CachedNetworkImage(
                    imageUrl: imageUrl,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    '#${id.toString().padLeft(3, '0')}',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Colors.white70,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  for (final type in types) TypeChip(type: type, large: true),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailBody extends StatelessWidget {
  const _DetailBody({required this.detail, required this.color});

  final PokemonDetail detail;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (detail.genus != null)
            Text(
              detail.genus!,
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          if (detail.flavorText != null) ...[
            const SizedBox(height: 6),
            Text(detail.flavorText!, style: textTheme.bodyMedium),
          ],
          const SizedBox(height: 16),
          _InfoRow(detail: detail),
          const SizedBox(height: 24),
          const _SectionTitle('Base stats'),
          for (final stat in detail.stats)
            StatBar(name: stat.name, value: stat.baseStat, color: color),
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              'Total  ${detail.totalStats}',
              style: textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 24),
          const _SectionTitle('Evolution'),
          if (detail.evolution.length > 1)
            EvolutionChainView(stages: detail.evolution, currentId: detail.id)
          else
            Text('This Pokémon does not evolve.', style: textTheme.bodyMedium),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.detail});

  final PokemonDetail detail;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    Widget item(String label, String value) => Expanded(
      child: Column(
        children: [
          Text(
            value,
            textAlign: TextAlign.center,
            style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 2),
          Text(label, style: textTheme.labelMedium),
        ],
      ),
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            item('Height', '${detail.heightMeters.toStringAsFixed(1)} m'),
            item('Weight', '${detail.weightKg.toStringAsFixed(1)} kg'),
            item(
              'Abilities',
              detail.abilities.map((ability) => ability.titleCase).join('\n'),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: Theme.of(
          context,
        ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
      ),
    );
  }
}

/// Favorites store the same light summary the list cards use.
PokemonSummary _summaryOf(PokemonDetail detail) => PokemonSummary(
  id: detail.id,
  name: detail.name,
  types: detail.types,
  imageUrl: detail.imageUrl,
);
