import 'package:pokedex/core/utils/json_map.dart';
import 'package:pokedex/shared/domain/pokemon_summary.dart';

/// Saves a PokemonSummary to local storage and reads it back. Kept out of
/// the entity so the domain layer has no idea how it is stored.
abstract final class PokemonSummaryJson {
  static JsonMap toJson(PokemonSummary pokemon) => {
    'id': pokemon.id,
    'name': pokemon.name,
    'types': pokemon.types,
    'imageUrl': pokemon.imageUrl,
  };

  static PokemonSummary fromJson(JsonMap json) => PokemonSummary(
    id: json['id'] as int,
    name: json['name'] as String,
    types: (json['types'] as List<dynamic>).cast<String>(),
    imageUrl: json['imageUrl'] as String,
  );
}
