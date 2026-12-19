abstract final class AppRoutes {
  static const pokedex = '/pokedex';
  static const favorites = '/favorites';
  static const dashboard = '/dashboard';
  static const settings = '/settings';

  /// Full screen, above the tabs.
  static const signIn = '/sign-in';

  /// Detail screen opened from the Pokédex tab.
  static String pokemonDetail(int id) => '$pokedex/pokemon/$id';

  /// Detail screen opened from the Favorites tab. It stays inside that
  /// tab, so Back returns to the favorites list.
  static String favoriteDetail(int id) => '$favorites/pokemon/$id';
}
