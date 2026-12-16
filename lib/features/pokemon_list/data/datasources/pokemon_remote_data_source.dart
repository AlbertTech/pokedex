import 'package:dio/dio.dart';
import 'package:pokedex/features/pokemon_list/data/models/pokemon_page_model.dart';

abstract interface class PokemonRemoteDataSource {
  Future<PokemonPageModel> fetchPage({required int offset, required int limit});

  Future<List<String>> fetchTypes(int id);
}

class PokemonRemoteDataSourceImpl implements PokemonRemoteDataSource {
  const PokemonRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<PokemonPageModel> fetchPage({
    required int offset,
    required int limit,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      'pokemon',
      queryParameters: {'offset': offset, 'limit': limit},
    );
    return PokemonPageModel.fromJson(response.data!);
  }

  /// Uses /pokemon-form instead of /pokemon: it has the types but is a
  /// few KB instead of a few hundred (no move list).
  @override
  Future<List<String>> fetchTypes(int id) async {
    final response = await _dio.get<Map<String, dynamic>>('pokemon-form/$id');
    final types = response.data!['types'] as List<dynamic>;
    return types
        .cast<Map<String, dynamic>>()
        .map(
          (entry) => (entry['type'] as Map<String, dynamic>)['name'] as String,
        )
        .toList();
  }
}
