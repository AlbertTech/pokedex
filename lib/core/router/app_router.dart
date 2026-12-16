import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:pokedex/core/router/app_routes.dart';
import 'package:pokedex/core/router/app_shell.dart';
import 'package:pokedex/core/widgets/placeholder_page.dart';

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
                  builder: (context, state) => const PlaceholderPage(
                    title: 'Pokédex',
                    icon: Icons.catching_pokemon,
                    comingIn: 'Pokémon list: Phase 2',
                  ),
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
                    comingIn: 'Favorites: Phase 5',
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
                    comingIn: 'Charts: Phase 6',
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
                    comingIn: 'Settings and login: Phases 7-9',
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
