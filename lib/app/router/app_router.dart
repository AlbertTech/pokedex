import 'package:go_router/go_router.dart';
import 'package:pokedex/app/router/app_shell.dart';
import 'package:pokedex/core/router/app_routes.dart';
import 'package:pokedex/features/auth/presentation/pages/sign_in_page.dart';
import 'package:pokedex/features/dashboard/presentation/pages/dashboard_page.dart';
import 'package:pokedex/features/favorites/presentation/pages/favorites_page.dart';
import 'package:pokedex/features/pokemon_detail/presentation/pages/pokemon_detail_page.dart';
import 'package:pokedex/features/pokemon_list/presentation/pages/pokemon_list_page.dart';
import 'package:pokedex/features/settings/presentation/pages/settings_page.dart';
import 'package:pokedex/shared/domain/pokemon_summary.dart';

abstract final class AppRouter {
  static GoRouter create() {
    return GoRouter(
      initialLocation: AppRoutes.pokedex,
      routes: [
        // Outside the tabs, so it covers the bottom navigation.
        GoRoute(
          path: AppRoutes.signIn,
          builder: (context, state) => const SignInPage(),
        ),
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
                  routes: [_detailRoute()],
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.favorites,
                  builder: (context, state) => const FavoritesPage(),
                  routes: [_detailRoute()],
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.dashboard,
                  builder: (context, state) => const DashboardPage(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.settings,
                  builder: (context, state) => const SettingsPage(),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  /// The detail screen, nested under each tab that can open it.
  static GoRoute _detailRoute() {
    return GoRoute(
      path: 'pokemon/:id',
      builder: (context, state) {
        // The card passes its summary so the detail page can show the
        // name and image (and run the Hero animation) before its own
        // data arrives.
        final preview = state.extra is PokemonSummary
            ? state.extra! as PokemonSummary
            : null;
        return PokemonDetailPage(
          id: int.tryParse(state.pathParameters['id'] ?? ''),
          previewName: preview?.displayName,
          previewImageUrl: preview?.imageUrl,
        );
      },
    );
  }
}
