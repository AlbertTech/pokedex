import 'package:pokedex/shared/domain/pokemon_summary.dart';

abstract interface class FavoritesRepository {
  /// Newest first.
  List<PokemonSummary> getFavorites();

  /// Emits the full list again after every change.
  Stream<List<PokemonSummary>> watchFavorites();

  Future<void> add(PokemonSummary pokemon);

  Future<void> remove(int id);
}
