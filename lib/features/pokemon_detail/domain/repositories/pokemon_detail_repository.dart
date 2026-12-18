import 'package:fpdart/fpdart.dart';
import 'package:pokedex/core/error/failures.dart';
import 'package:pokedex/features/pokemon_detail/domain/entities/pokemon_detail.dart';

abstract interface class PokemonDetailRepository {
  Future<Either<Failure, PokemonDetail>> getDetail(int id);
}
