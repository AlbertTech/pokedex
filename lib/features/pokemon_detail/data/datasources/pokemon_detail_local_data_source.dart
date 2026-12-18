import 'package:pokedex/core/storage/json_store.dart';
import 'package:pokedex/features/pokemon_detail/data/models/pokemon_detail_json.dart';
import 'package:pokedex/features/pokemon_detail/domain/entities/pokemon_detail.dart';

/// Every detail screen opened online, keyed by id, for offline use.
class PokemonDetailLocalDataSource {
  const PokemonDetailLocalDataSource(this._store);

  final JsonStore _store;

  Future<void> save(PokemonDetail detail) =>
      _store.write('${detail.id}', PokemonDetailJson.toJson(detail));

  PokemonDetail? read(int id) {
    final json = _store.read('$id');
    return json == null ? null : PokemonDetailJson.fromJson(json);
  }
}
