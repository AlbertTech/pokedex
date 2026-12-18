import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';
import 'package:pokedex/core/constants/api_constants.dart';
import 'package:pokedex/core/error/dio_error_mapper.dart';
import 'package:pokedex/core/error/failures.dart';
import 'package:pokedex/features/pokemon_list/data/datasources/pokemon_remote_data_source.dart';
import 'package:pokedex/features/pokemon_list/data/models/pokemon_page_model.dart';
import 'package:pokedex/features/pokemon_list/data/repositories/pokemon_index_filter.dart';
import 'package:pokedex/features/pokemon_list/domain/entities/pokemon_filter.dart';
import 'package:pokedex/features/pokemon_list/domain/entities/pokemon_page.dart';
import 'package:pokedex/features/pokemon_list/domain/entities/pokemon_summary.dart';
import 'package:pokedex/features/pokemon_list/domain/repositories/pokemon_list_repository.dart';

class PokemonListRepositoryImpl implements PokemonListRepository {
  PokemonListRepositoryImpl(this._remote);

  final PokemonRemoteDataSource _remote;

  // Both are fetched on first use and kept for the life of the app,
  // so typing more letters or paging through results costs no extra
  // list requests.
  List<NamedResourceModel>? _index;
  final _typeMembers = <String, Set<int>>{};

  @override
  Future<Either<Failure, PokemonPage>> getPage({
    required int offset,
    required int limit,
    PokemonFilter filter = const PokemonFilter(),
  }) async {
    try {
      final page = filter.isEmpty
          ? await _serverPage(offset: offset, limit: limit)
          : await _filteredPage(filter, offset: offset, limit: limit);
      return Right(page);
    } on DioException catch (exception) {
      return Left(mapDioException(exception));
    } catch (_) {
      return const Left(UnknownFailure());
    }
  }

  /// No filter: the API pages the list for us.
  Future<PokemonPage> _serverPage({
    required int offset,
    required int limit,
  }) async {
    final page = await _remote.fetchPage(offset: offset, limit: limit);
    final items = await Future.wait(page.results.map(_toSummary));
    return PokemonPage(items: items, hasMore: page.next != null);
  }

  /// With a filter: search the cached name list, then page the matches.
  Future<PokemonPage> _filteredPage(
    PokemonFilter filter, {
    required int offset,
    required int limit,
  }) async {
    final index = _index ??= await _remote.fetchIndex();
    final type = filter.type;
    final allowedIds = type == null ? null : await _membersOf(type);

    final matches = filterIndex(
      index,
      query: filter.query,
      allowedIds: allowedIds,
    );
    final slice = matches.skip(offset).take(limit);
    final items = await Future.wait(slice.map(_toSummary));
    return PokemonPage(items: items, hasMore: offset + limit < matches.length);
  }

  Future<Set<int>> _membersOf(String type) async =>
      _typeMembers[type] ??= await _remote.fetchTypeMemberIds(type);

  /// The list endpoints have no types, so they are fetched for every
  /// Pokemon on the page in parallel rather than one after another.
  Future<PokemonSummary> _toSummary(NamedResourceModel entry) async {
    return PokemonSummary(
      id: entry.id,
      name: entry.name,
      types: await _typesOrEmpty(entry.id),
      imageUrl: ApiConstants.artworkUrl(entry.id),
    );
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
