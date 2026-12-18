import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';
import 'package:pokedex/core/constants/api_constants.dart';
import 'package:pokedex/core/error/dio_error_mapper.dart';
import 'package:pokedex/core/error/failures.dart';
import 'package:pokedex/features/pokemon_detail/data/datasources/pokemon_detail_local_data_source.dart';
import 'package:pokedex/features/pokemon_detail/data/datasources/pokemon_detail_remote_data_source.dart';
import 'package:pokedex/features/pokemon_detail/data/models/pokemon_model.dart';
import 'package:pokedex/features/pokemon_detail/domain/entities/pokemon_detail.dart';
import 'package:pokedex/features/pokemon_detail/domain/repositories/pokemon_detail_repository.dart';

class PokemonDetailRepositoryImpl implements PokemonDetailRepository {
  const PokemonDetailRepositoryImpl(this._remote, this._local);

  final PokemonDetailRemoteDataSource _remote;
  final PokemonDetailLocalDataSource _local;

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

      final detail = PokemonDetail(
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
      );
      await _saveForOffline(detail);
      return Right(detail);
    } on DioException catch (exception) {
      // Offline (or the server is down): show the copy saved on an
      // earlier visit, if there is one.
      final saved = _readSaved(id);
      return saved == null ? Left(mapDioException(exception)) : Right(saved);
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

  /// Saving is a bonus: a storage error must never fail an online load.
  Future<void> _saveForOffline(PokemonDetail detail) async {
    try {
      await _local.save(detail);
    } catch (_) {
      // Ignored on purpose.
    }
  }

  PokemonDetail? _readSaved(int id) {
    try {
      return _local.read(id);
    } catch (_) {
      return null;
    }
  }
}
