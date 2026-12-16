/// Raw response of GET /pokemon?offset=&limit=
class PokemonPageModel {
  const PokemonPageModel({
    required this.count,
    required this.next,
    required this.results,
  });

  factory PokemonPageModel.fromJson(Map<String, dynamic> json) {
    return PokemonPageModel(
      count: json['count'] as int,
      next: json['next'] as String?,
      results: (json['results'] as List<dynamic>)
          .cast<Map<String, dynamic>>()
          .map(NamedResourceModel.fromJson)
          .toList(),
    );
  }

  final int count;
  final String? next;
  final List<NamedResourceModel> results;
}

class NamedResourceModel {
  const NamedResourceModel({required this.name, required this.url});

  factory NamedResourceModel.fromJson(Map<String, dynamic> json) {
    return NamedResourceModel(
      name: json['name'] as String,
      url: json['url'] as String,
    );
  }

  final String name;
  final String url;

  /// The list endpoint has no id field, so read it from the URL:
  /// https://pokeapi.co/api/v2/pokemon/25/ -> 25
  int get id => int.parse(
    Uri.parse(url).pathSegments.where((segment) => segment.isNotEmpty).last,
  );
}
