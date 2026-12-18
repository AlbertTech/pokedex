import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';
import 'package:pokedex/core/constants/api_constants.dart';
import 'package:pokedex/core/error/dio_error_mapper.dart';
import 'package:pokedex/core/error/failures.dart';
import 'package:pokedex/features/pokemon_list/data/datasources/pokemon_remote_data_source.dart';
import 'package:pokedex/features/pokemon_list/domain/entities/pokemon_page.dart';
import 'package:pokedex/features/pokemon_list/domain/entities/pokemon_summary.dart';
import 'package:pokedex/features/pokemon_list/domain/repositories/pokemon_list_repository.dart';

class PokemonListRepositoryImpl implements PokemonListRepository {
  const PokemonListRepositoryImpl(this._remote);

  final PokemonRemoteDataSource _remote;

  @override
  Future<Either<Failure, PokemonPage>> getPage({
    required int offset,
    required int limit,
  }) async {
    try {
      final page = await _remote.fetchPage(offset: offset, limit: limit);

      // The list endpoint has no types, so fetch them for every
      // Pokemon on the page in parallel rather than one after another.
      final items = await Future.wait(
        page.results.map(
          (result) async => PokemonSummary(
            id: result.id,
            name: result.name,
            types: await _typesOrEmpty(result.id),
            imageUrl: ApiConstants.artworkUrl(result.id),
          ),
        ),
      );
      return Right(PokemonPage(items: items, hasMore: page.next != null));
    } on DioException catch (exception) {
      return Left(mapDioException(exception));
    } catch (_) {
      return const Left(UnknownFailure());
    }
  }

  /// One missing type lookup should not fail the whole page:
  /// the card just shows no type chips.
  Future<List<String>> _typesOrEmpty(int id) async {
    try {
      return await _remote.fetchTypes(id);
    } catch (_) {
      return const [];
    }
  }
}
