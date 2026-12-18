abstract final class ApiConstants {
  static const pokeApiBaseUrl = 'https://pokeapi.co/api/v2/';
  static const pageSize = 20;

  /// Higher than the number of Pokemon, so one request returns every name.
  static const allPokemonLimit = 100000;

  static String artworkUrl(int id) =>
      'https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/$id.png';
}
