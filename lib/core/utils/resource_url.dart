/// PokéAPI links resources by URL, not id:
/// https://pokeapi.co/api/v2/pokemon-species/25/ -> 25
int idFromResourceUrl(String url) => int.parse(
  Uri.parse(url).pathSegments.where((segment) => segment.isNotEmpty).last,
);
