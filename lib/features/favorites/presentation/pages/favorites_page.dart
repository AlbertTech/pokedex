import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:pokedex/core/router/app_routes.dart';
import 'package:pokedex/core/widgets/empty_view.dart';
import 'package:pokedex/features/favorites/presentation/cubit/favorites_cubit.dart';
import 'package:pokedex/shared/widgets/pokemon_card.dart';

class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final favorites = context.select(
      (FavoritesCubit cubit) => cubit.state.items,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Favorites')),
      body: favorites.isEmpty
          ? const EmptyView(
              message:
                  'No favorites yet.\nTap the heart on a Pokémon to save it '
                  'here. Favorites work offline too.',
            )
          : GridView.builder(
              padding: const EdgeInsets.all(12),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 220,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.78,
              ),
              itemCount: favorites.length,
              itemBuilder: (context, index) {
                final pokemon = favorites[index];
                return PokemonCard(
                  pokemon: pokemon,
                  onTap: () => context.push(
                    AppRoutes.favoriteDetail(pokemon.id),
                    extra: pokemon,
                  ),
                );
              },
            ),
    );
  }
}
