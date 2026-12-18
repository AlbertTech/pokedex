part of 'favorites_cubit.dart';

class FavoritesState extends Equatable {
  const FavoritesState(this.items);

  /// Newest first.
  final List<PokemonSummary> items;

  bool contains(int id) => items.any((pokemon) => pokemon.id == id);

  @override
  List<Object?> get props => [items];
}
