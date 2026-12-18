import 'package:equatable/equatable.dart';
import 'package:pokedex/core/utils/string_extensions.dart';

class PokemonStat extends Equatable {
  const PokemonStat({required this.name, required this.baseStat});

  /// PokéAPI name, e.g. 'special-attack'.
  final String name;
  final int baseStat;

  @override
  List<Object?> get props => [name, baseStat];
}

class EvolutionStage extends Equatable {
  const EvolutionStage({
    required this.id,
    required this.name,
    required this.imageUrl,
    this.minLevel,
  });

  final int id;
  final String name;
  final String imageUrl;

  /// Level needed to evolve into this stage; null for the first stage or
  /// for evolutions triggered another way (stones, trading, friendship).
  final int? minLevel;

  String get displayName => name.titleCase;

  @override
  List<Object?> get props => [id, name, imageUrl, minLevel];
}

class PokemonDetail extends Equatable {
  const PokemonDetail({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.types,
    required this.heightMeters,
    required this.weightKg,
    required this.stats,
    required this.abilities,
    required this.evolution,
    this.genus,
    this.flavorText,
  });

  final int id;
  final String name;
  final String imageUrl;
  final List<String> types;
  final double heightMeters;
  final double weightKg;
  final List<PokemonStat> stats;
  final List<String> abilities;
  final List<EvolutionStage> evolution;

  /// e.g. 'Seed Pokémon'. Null if the species data couldn't be loaded.
  final String? genus;
  final String? flavorText;

  String get displayName => name.titleCase;
  String get displayNumber => '#${id.toString().padLeft(3, '0')}';
  int get totalStats => stats.fold(0, (sum, stat) => sum + stat.baseStat);

  @override
  List<Object?> get props => [
    id,
    name,
    imageUrl,
    types,
    heightMeters,
    weightKg,
    stats,
    abilities,
    evolution,
    genus,
    flavorText,
  ];
}
