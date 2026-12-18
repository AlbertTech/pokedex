import 'package:equatable/equatable.dart';
import 'package:pokedex/shared/domain/pokemon_summary.dart';

class PokemonPage extends Equatable {
  const PokemonPage({
    required this.items,
    required this.hasMore,
    this.fromCache = false,
  });

  final List<PokemonSummary> items;
  final bool hasMore;

  /// True when the network failed and these came from the device.
  final bool fromCache;

  @override
  List<Object?> get props => [items, hasMore, fromCache];
}
