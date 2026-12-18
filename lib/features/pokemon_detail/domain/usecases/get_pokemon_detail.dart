import 'package:fpdart/fpdart.dart';
import 'package:pokedex/core/error/failures.dart';
import 'package:pokedex/features/pokemon_detail/domain/entities/pokemon_detail.dart';
import 'package:pokedex/features/pokemon_detail/domain/repositories/pokemon_detail_repository.dart';

class GetPokemonDetail {
  const GetPokemonDetail(this._repository);

  final PokemonDetailRepository _repository;

  Future<Either<Failure, PokemonDetail>> call(int id) =>
      _repository.getDetail(id);
}
