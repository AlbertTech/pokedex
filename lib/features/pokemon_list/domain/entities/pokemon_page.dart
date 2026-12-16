import 'package:equatable/equatable.dart';
import 'package:pokedex/features/pokemon_list/domain/entities/pokemon_summary.dart';

class PokemonPage extends Equatable {
  const PokemonPage({required this.items, required this.hasMore});

  final List<PokemonSummary> items;
  final bool hasMore;

  @override
  List<Object?> get props => [items, hasMore];
}
