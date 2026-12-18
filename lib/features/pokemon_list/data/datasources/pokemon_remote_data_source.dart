import 'package:dio/dio.dart';
import 'package:pokedex/core/constants/api_constants.dart';
import 'package:pokedex/core/utils/resource_url.dart';
import 'package:pokedex/features/pokemon_list/data/models/pokemon_page_model.dart';

abstract interface class PokemonRemoteDataSource {
  Future<PokemonPageModel> fetchPage({required int offset, required int limit});

  Future<List<String>> fetchTypes(int id);

  /// Name and id of every Pokemon, for searching.
  Future<List<NamedResourceModel>> fetchIndex();

  /// Ids of every Pokemon that has [type].
  Future<Set<int>> fetchTypeMemberIds(String type);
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

  /// The API has no search endpoint, but the full name list is small
  /// (about 1,300 entries), so it is fetched once and searched locally.
  @override
  Future<List<NamedResourceModel>> fetchIndex() async {
    final response = await _dio.get<Map<String, dynamic>>(
      'pokemon',
      queryParameters: {'limit': ApiConstants.allPokemonLimit},
    );
    return PokemonPageModel.fromJson(response.data!).results;
  }

  @override
  Future<Set<int>> fetchTypeMemberIds(String type) async {
    final response = await _dio.get<Map<String, dynamic>>('type/$type');
    final members = response.data!['pokemon'] as List<dynamic>;
    return members
        .cast<Map<String, dynamic>>()
        .map(
          (entry) => idFromResourceUrl(
            (entry['pokemon'] as Map<String, dynamic>)['url'] as String,
          ),
        )
        .toSet();
  }
}
