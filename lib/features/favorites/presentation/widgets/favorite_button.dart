import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pokedex/features/favorites/presentation/cubit/favorites_cubit.dart';
import 'package:pokedex/shared/domain/pokemon_summary.dart';

/// Heart icon that adds or removes [pokemon] from favorites.
class FavoriteButton extends StatelessWidget {
  const FavoriteButton({required this.pokemon, super.key});

  final PokemonSummary pokemon;

  @override
  Widget build(BuildContext context) {
    final isFavorite = context.select(
      (FavoritesCubit cubit) => cubit.state.contains(pokemon.id),
    );

    return IconButton(
      tooltip: isFavorite ? 'Remove from favorites' : 'Add to favorites',
      icon: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        transitionBuilder: (child, animation) =>
            ScaleTransition(scale: animation, child: child),
        child: Icon(
          isFavorite ? Icons.favorite : Icons.favorite_border,
          key: ValueKey(isFavorite),
        ),
      ),
      onPressed: () => context.read<FavoritesCubit>().toggle(pokemon),
    );
  }
}
