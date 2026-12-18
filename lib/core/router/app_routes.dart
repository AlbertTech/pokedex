abstract final class AppRoutes {
  static const pokedex = '/pokedex';
  static const favorites = '/favorites';
  static const dashboard = '/dashboard';
  static const settings = '/settings';

  static String pokemonDetail(int id) => '$pokedex/pokemon/$id';
}
