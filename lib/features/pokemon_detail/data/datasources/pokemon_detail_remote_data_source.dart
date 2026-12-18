import 'package:dio/dio.dart';
import 'package:pokedex/features/pokemon_detail/data/models/evolution_chain_model.dart';
import 'package:pokedex/features/pokemon_detail/data/models/pokemon_model.dart';
import 'package:pokedex/features/pokemon_detail/domain/entities/pokemon_detail.dart';

abstract interface class PokemonDetailRemoteDataSource {
  Future<PokemonModel> fetchPokemon(int id);

  Future<SpeciesModel> fetchSpecies(int id);

  Future<List<EvolutionStage>> fetchEvolutionChain(String url);
}

class PokemonDetailRemoteDataSourceImpl
    implements PokemonDetailRemoteDataSource {
  const PokemonDetailRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<PokemonModel> fetchPokemon(int id) async {
    final response = await _dio.get<Map<String, dynamic>>('pokemon/$id');
    return PokemonModel.fromJson(response.data!);
  }

  @override
  Future<SpeciesModel> fetchSpecies(int id) async {
    final response = await _dio.get<Map<String, dynamic>>(
      'pokemon-species/$id',
    );
    return SpeciesModel.fromJson(response.data!);
  }

  /// The species response gives the chain as a full URL; Dio uses a full
  /// URL as-is instead of adding the base URL.
  @override
  Future<List<EvolutionStage>> fetchEvolutionChain(String url) async {
    final response = await _dio.get<Map<String, dynamic>>(url);
    return parseEvolutionChain(response.data!);
  }
}
