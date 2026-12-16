abstract final class ApiConstants {
  static const pokeApiBaseUrl = 'https://pokeapi.co/api/v2/';
  static const pageSize = 20;

  static String artworkUrl(int id) =>
      'https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/$id.png';
}
