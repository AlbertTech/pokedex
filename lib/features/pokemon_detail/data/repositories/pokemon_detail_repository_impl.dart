import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';
import 'package:pokedex/core/constants/api_constants.dart';
import 'package:pokedex/core/error/dio_error_mapper.dart';
import 'package:pokedex/core/error/failures.dart';
import 'package:pokedex/features/pokemon_detail/data/datasources/pokemon_detail_remote_data_source.dart';
import 'package:pokedex/features/pokemon_detail/data/models/pokemon_model.dart';
import 'package:pokedex/features/pokemon_detail/domain/entities/pokemon_detail.dart';
import 'package:pokedex/features/pokemon_detail/domain/repositories/pokemon_detail_repository.dart';

class PokemonDetailRepositoryImpl implements PokemonDetailRepository {
  const PokemonDetailRepositoryImpl(this._remote);

  final PokemonDetailRemoteDataSource _remote;

  @override
  Future<Either<Failure, PokemonDetail>> getDetail(int id) async {
    try {
      // Pokémon and species don't depend on each other: start both, then
      // wait. The evolution chain needs the species' URL, so it comes after.
      final pokemonFuture = _remote.fetchPokemon(id);
      final speciesFuture = _speciesOrNull(id);

      final pokemon = await pokemonFuture;
      final species = await speciesFuture;
      final chainUrl = species?.evolutionChainUrl;
      final evolution = chainUrl == null
          ? const <EvolutionStage>[]
          : await _evolutionOrEmpty(chainUrl);

      return Right(
        PokemonDetail(
          id: pokemon.id,
          name: pokemon.name,
          imageUrl: ApiConstants.artworkUrl(pokemon.id),
          types: pokemon.types,
          heightMeters: pokemon.height / 10,
          weightKg: pokemon.weight / 10,
          stats: pokemon.stats,
          abilities: pokemon.abilities,
          evolution: evolution,
          genus: species?.genus,
          flavorText: species?.flavorText,
        ),
      );
    } on DioException catch (exception) {
      return Left(mapDioException(exception));
    } catch (_) {
      return const Left(UnknownFailure());
    }
  }

  /// The species is extra information: without it the page still shows
  /// stats, just no description or evolution chain.
  Future<SpeciesModel?> _speciesOrNull(int id) async {
    try {
      return await _remote.fetchSpecies(id);
    } catch (_) {
      return null;
    }
  }

  Future<List<EvolutionStage>> _evolutionOrEmpty(String url) async {
    try {
      return await _remote.fetchEvolutionChain(url);
    } catch (_) {
      return const [];
    }
  }
}
