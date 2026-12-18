import 'package:pokedex/core/utils/json_map.dart';
import 'package:pokedex/features/pokemon_detail/domain/entities/pokemon_detail.dart';

List<JsonMap> _list(Object? value) => (value as List<dynamic>).cast<JsonMap>();

String _nameOf(JsonMap entry, String key) =>
    (entry[key] as JsonMap)['name'] as String;

/// GET /pokemon/{id}
class PokemonModel {
  const PokemonModel({
    required this.id,
    required this.name,
    required this.height,
    required this.weight,
    required this.types,
    required this.stats,
    required this.abilities,
  });

  factory PokemonModel.fromJson(JsonMap json) {
    return PokemonModel(
      id: json['id'] as int,
      name: json['name'] as String,
      height: json['height'] as int,
      weight: json['weight'] as int,
      types: _list(json['types']).map((t) => _nameOf(t, 'type')).toList(),
      stats: _list(json['stats'])
          .map(
            (s) => PokemonStat(
              name: _nameOf(s, 'stat'),
              baseStat: s['base_stat'] as int,
            ),
          )
          .toList(),
      abilities: _list(
        json['abilities'],
      ).map((a) => _nameOf(a, 'ability')).toList(),
    );
  }

  final int id;
  final String name;

  /// Decimetres, as the API sends it.
  final int height;

  /// Hectograms, as the API sends it.
  final int weight;
  final List<String> types;
  final List<PokemonStat> stats;
  final List<String> abilities;
}

/// GET /pokemon-species/{id}
class SpeciesModel {
  const SpeciesModel({this.genus, this.flavorText, this.evolutionChainUrl});

  factory SpeciesModel.fromJson(JsonMap json) {
    bool isEnglish(JsonMap entry) => _nameOf(entry, 'language') == 'en';

    final genus = _list(json['genera']).where(isEnglish).firstOrNull;
    final flavor = _list(
      json['flavor_text_entries'],
    ).where(isEnglish).firstOrNull;

    return SpeciesModel(
      genus: genus?['genus'] as String?,
      flavorText: flavor == null
          ? null
          : cleanFlavorText(flavor['flavor_text'] as String),
      evolutionChainUrl:
          (json['evolution_chain'] as JsonMap?)?['url'] as String?,
    );
  }

  final String? genus;
  final String? flavorText;
  final String? evolutionChainUrl;

  /// The game text contains line breaks and form-feed characters from the
  /// original cartridges; turn them into normal spaces.
  static String cleanFlavorText(String raw) => raw
      .replaceAll(RegExp(r'[\n\f\r]'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
}
