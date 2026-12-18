import 'package:pokedex/core/storage/json_store.dart';
import 'package:pokedex/shared/data/pokemon_summary_json.dart';
import 'package:pokedex/shared/domain/pokemon_summary.dart';

/// Every Pokemon card loaded online, keyed by id, for offline use.
class PokemonListLocalDataSource {
  const PokemonListLocalDataSource(this._store);

  final JsonStore _store;

  Future<void> saveAll(List<PokemonSummary> items) => _store.writeAll({
    for (final pokemon in items)
      '${pokemon.id}': PokemonSummaryJson.toJson(pokemon),
  });

  /// Sorted by Pokédex number, the same order as the online list.
  List<PokemonSummary> readAll() =>
      _store.readAll().map(PokemonSummaryJson.fromJson).toList()
        ..sort((a, b) => a.id.compareTo(b.id));
}
