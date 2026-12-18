import 'package:fpdart/fpdart.dart';
import 'package:pokedex/core/error/failures.dart';
import 'package:pokedex/features/pokemon_list/domain/entities/pokemon_filter.dart';
import 'package:pokedex/features/pokemon_list/domain/entities/pokemon_page.dart';

abstract interface class PokemonListRepository {
  Future<Either<Failure, PokemonPage>> getPage({
    required int offset,
    required int limit,
    PokemonFilter filter = const PokemonFilter(),
  });
}
