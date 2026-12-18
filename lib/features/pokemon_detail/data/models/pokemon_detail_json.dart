import 'package:pokedex/core/utils/json_map.dart';
import 'package:pokedex/features/pokemon_detail/domain/entities/pokemon_detail.dart';

/// Saves a PokemonDetail on the device and reads it back.
///
/// This is not the API format: the API response is hundreds of KB (it
/// lists every move), while this keeps only what the screen shows.
abstract final class PokemonDetailJson {
  static JsonMap toJson(PokemonDetail detail) => {
    'id': detail.id,
    'name': detail.name,
    'imageUrl': detail.imageUrl,
    'types': detail.types,
    'heightMeters': detail.heightMeters,
    'weightKg': detail.weightKg,
    'stats': [
      for (final stat in detail.stats)
        {'name': stat.name, 'baseStat': stat.baseStat},
    ],
    'abilities': detail.abilities,
    'evolution': [
      for (final stage in detail.evolution)
        {
          'id': stage.id,
          'name': stage.name,
          'imageUrl': stage.imageUrl,
          'minLevel': stage.minLevel,
        },
    ],
    'genus': detail.genus,
    'flavorText': detail.flavorText,
  };

  static PokemonDetail fromJson(JsonMap json) => PokemonDetail(
    id: json['id'] as int,
    name: json['name'] as String,
    imageUrl: json['imageUrl'] as String,
    types: _strings(json['types']),
    heightMeters: (json['heightMeters'] as num).toDouble(),
    weightKg: (json['weightKg'] as num).toDouble(),
    stats: [
      for (final stat in _objects(json['stats']))
        PokemonStat(
          name: stat['name'] as String,
          baseStat: stat['baseStat'] as int,
        ),
    ],
    abilities: _strings(json['abilities']),
    evolution: [
      for (final stage in _objects(json['evolution']))
        EvolutionStage(
          id: stage['id'] as int,
          name: stage['name'] as String,
          imageUrl: stage['imageUrl'] as String,
          minLevel: stage['minLevel'] as int?,
        ),
    ],
    genus: json['genus'] as String?,
    flavorText: json['flavorText'] as String?,
  );

  static List<String> _strings(Object? value) =>
      (value! as List<dynamic>).cast<String>();

  static List<JsonMap> _objects(Object? value) =>
      (value! as List<dynamic>).cast<JsonMap>();
}
