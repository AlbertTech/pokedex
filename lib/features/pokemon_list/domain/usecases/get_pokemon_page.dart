import 'package:fpdart/fpdart.dart';
import 'package:pokedex/core/error/failures.dart';
import 'package:pokedex/features/pokemon_list/domain/entities/pokemon_filter.dart';
import 'package:pokedex/features/pokemon_list/domain/entities/pokemon_page.dart';
import 'package:pokedex/features/pokemon_list/domain/repositories/pokemon_list_repository.dart';

class GetPokemonPage {
  const GetPokemonPage(this._repository);

  final PokemonListRepository _repository;

  Future<Either<Failure, PokemonPage>> call({
    required int offset,
    required int limit,
    PokemonFilter filter = const PokemonFilter(),
  }) => _repository.getPage(offset: offset, limit: limit, filter: filter);
}
