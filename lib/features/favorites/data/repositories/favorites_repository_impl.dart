import 'package:pokedex/core/storage/json_store.dart';
import 'package:pokedex/core/utils/json_map.dart';
import 'package:pokedex/features/favorites/domain/repositories/favorites_repository.dart';
import 'package:pokedex/shared/data/pokemon_summary_json.dart';
import 'package:pokedex/shared/domain/pokemon_summary.dart';

class FavoritesRepositoryImpl implements FavoritesRepository {
  FavoritesRepositoryImpl(this._store, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  static const _savedAtKey = 'savedAt';

  final JsonStore _store;

  /// Injectable so tests can control the save order.
  final DateTime Function() _now;

  @override
  List<PokemonSummary> getFavorites() {
    final entries = _store.readAll()
      ..sort((a, b) => _savedAt(b).compareTo(_savedAt(a)));
    return entries.map(PokemonSummaryJson.fromJson).toList();
  }

  @override
  Stream<List<PokemonSummary>> watchFavorites() =>
      _store.changes.map((_) => getFavorites());

  @override
  Future<void> add(PokemonSummary pokemon) => _store.write('${pokemon.id}', {
    ...PokemonSummaryJson.toJson(pokemon),
    _savedAtKey: _now().millisecondsSinceEpoch,
  });

  @override
  Future<void> remove(int id) => _store.delete('$id');

  static int _savedAt(JsonMap json) => json[_savedAtKey] as int? ?? 0;
}
