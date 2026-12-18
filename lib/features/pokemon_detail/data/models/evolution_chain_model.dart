import 'package:pokedex/core/constants/api_constants.dart';
import 'package:pokedex/core/utils/json_map.dart';
import 'package:pokedex/core/utils/resource_url.dart';
import 'package:pokedex/features/pokemon_detail/domain/entities/pokemon_detail.dart';

/// GET /evolution-chain/{id}
///
/// The chain is a tree (Eevee has eight branches), so it is walked
/// breadth-first: every stage of one level comes before the next level.
List<EvolutionStage> parseEvolutionChain(JsonMap json) {
  final stages = <EvolutionStage>[];
  final queue = <JsonMap>[json['chain'] as JsonMap];

  while (queue.isNotEmpty) {
    final node = queue.removeAt(0);
    final species = node['species'] as JsonMap;
    final details = (node['evolution_details'] as List<dynamic>)
        .cast<JsonMap>();
    final id = idFromResourceUrl(species['url'] as String);

    stages.add(
      EvolutionStage(
        id: id,
        name: species['name'] as String,
        imageUrl: ApiConstants.artworkUrl(id),
        minLevel: details.isEmpty ? null : details.first['min_level'] as int?,
      ),
    );
    queue.addAll((node['evolves_to'] as List<dynamic>).cast<JsonMap>());
  }
  return stages;
}
