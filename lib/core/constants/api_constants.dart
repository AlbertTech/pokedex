abstract final class ApiConstants {
  static const pokeApiBaseUrl = 'https://pokeapi.co/api/v2/';
  static const pageSize = 20;

  /// Demo sign-in only: PokéAPI has no accounts, so the login, refresh and
  /// profile calls go to DummyJSON's free auth API.
  static const authBaseUrl = 'https://dummyjson.com/';

  /// Short on purpose, so the automatic token refresh is easy to see.
  static const accessTokenMinutes = 1;

  /// Higher than the number of Pokemon, so one request returns every name.
  static const allPokemonLimit = 100000;

  static String artworkUrl(int id) =>
      'https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/$id.png';
}
