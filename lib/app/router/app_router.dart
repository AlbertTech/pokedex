import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:pokedex/app/router/app_shell.dart';
import 'package:pokedex/core/router/app_routes.dart';
import 'package:pokedex/core/widgets/placeholder_page.dart';
import 'package:pokedex/features/pokemon_detail/presentation/pages/pokemon_detail_page.dart';
import 'package:pokedex/features/pokemon_list/domain/entities/pokemon_summary.dart';
import 'package:pokedex/features/pokemon_list/presentation/pages/pokemon_list_page.dart';

abstract final class AppRouter {
  static GoRouter create() {
    return GoRouter(
      initialLocation: AppRoutes.pokedex,
      routes: [
        // One branch per tab. indexedStack keeps each tab's state and
        // scroll position when the user switches tabs.
        StatefulShellRoute.indexedStack(
          builder: (context, state, navigationShell) =>
              AppShell(navigationShell: navigationShell),
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.pokedex,
                  builder: (context, state) => const PokemonListPage(),
                  routes: [
                    GoRoute(
                      path: 'pokemon/:id',
                      builder: (context, state) {
                        // The list passes its summary so the detail page can
                        // show the name and image (and run the Hero
                        // animation) before its own data arrives.
                        final preview = state.extra is PokemonSummary
                            ? state.extra! as PokemonSummary
                            : null;
                        return PokemonDetailPage(
                          id: int.tryParse(state.pathParameters['id'] ?? ''),
                          previewName: preview?.displayName,
                          previewImageUrl: preview?.imageUrl,
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.favorites,
                  builder: (context, state) => const PlaceholderPage(
                    title: 'Favorites',
                    icon: Icons.favorite,
                    comingIn: 'Coming soon',
                  ),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.dashboard,
                  builder: (context, state) => const PlaceholderPage(
                    title: 'Dashboard',
                    icon: Icons.insights,
                    comingIn: 'Coming soon',
                  ),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.settings,
                  builder: (context, state) => const PlaceholderPage(
                    title: 'Settings',
                    icon: Icons.settings,
                    comingIn: 'Coming soon',
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
