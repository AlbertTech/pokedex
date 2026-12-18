import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pokedex/core/bloc/event_transformers.dart';
import 'package:pokedex/core/constants/api_constants.dart';
import 'package:pokedex/core/error/failures.dart';
import 'package:pokedex/features/pokemon_list/domain/entities/pokemon_filter.dart';
import 'package:pokedex/features/pokemon_list/domain/usecases/get_pokemon_page.dart';
import 'package:pokedex/shared/domain/pokemon_summary.dart';

part 'pokemon_list_event.dart';
part 'pokemon_list_state.dart';

class PokemonListBloc extends Bloc<PokemonListEvent, PokemonListState> {
  PokemonListBloc(
    this._getPokemonPage, {
    Duration searchDebounce = const Duration(milliseconds: 300),
  }) : super(const PokemonListState()) {
    // Paging uses droppable(): while a page is loading, new paging events
    // are ignored. Scrolling fires many "next page" events, and this keeps
    // it to one request at a time, so pages never load twice or out of order.
    on<PokemonListPagingEvent>(_onPagingEvent, transformer: droppable());

    // Typing waits for a pause, then only the latest text is searched.
    on<PokemonListQueryChanged>(
      _onQueryChanged,
      transformer: debounceRestartable(searchDebounce),
    );

    // A new type chip cancels the search for the previous one.
    on<PokemonListTypeSelected>(_onTypeSelected, transformer: restartable());
  }

  final GetPokemonPage _getPokemonPage;

  Future<void> _onPagingEvent(
    PokemonListPagingEvent event,
    Emitter<PokemonListState> emit,
  ) {
    return switch (event) {
      PokemonListStarted() || PokemonListRefreshed() => _loadFirstPage(emit),
      PokemonListNextPageRequested() => _loadNextPage(emit),
    };
  }

  Future<void> _onQueryChanged(
    PokemonListQueryChanged event,
    Emitter<PokemonListState> emit,
  ) => _applyFilter(state.filter.withQuery(event.query), emit);

  Future<void> _onTypeSelected(
    PokemonListTypeSelected event,
    Emitter<PokemonListState> emit,
  ) => _applyFilter(state.filter.withType(event.type), emit);

  Future<void> _applyFilter(
    PokemonFilter filter,
    Emitter<PokemonListState> emit,
  ) async {
    // Typing a trailing space changes the text but not the search.
    if (filter == state.filter) return;

    // Clear the old results so they are never shown under the new search.
    emit(PokemonListState(status: PokemonListStatus.loading, filter: filter));
    await _loadFirstPage(emit);
  }

  Future<void> _loadFirstPage(Emitter<PokemonListState> emit) async {
    final filter = state.filter;
    emit(state.copyWith(status: PokemonListStatus.loading));

    final result = await _getPokemonPage(
      offset: 0,
      limit: ApiConstants.pageSize,
      filter: filter,
    );

    // The search changed while this request was running: its result
    // belongs to the old search, so drop it.
    if (state.filter != filter) return;

    result.fold(
      (failure) => emit(
        state.copyWith(status: PokemonListStatus.failure, failure: failure),
      ),
      (page) => emit(
        PokemonListState(
          status: PokemonListStatus.success,
          items: page.items,
          hasMore: page.hasMore,
          filter: filter,
          isOffline: page.fromCache,
        ),
      ),
    );
  }

  Future<void> _loadNextPage(Emitter<PokemonListState> emit) async {
    if (!state.hasMore || state.items.isEmpty) return;

    final filter = state.filter;
    final offset = state.items.length;
    emit(state.copyWith(status: PokemonListStatus.loading));

    final result = await _getPokemonPage(
      offset: offset,
      limit: ApiConstants.pageSize,
      filter: filter,
    );

    // Same check as above: never append a page of the old search.
    if (state.filter != filter) return;

    result.fold(
      // Keep the Pokemon already loaded; the footer shows Retry.
      (failure) => emit(
        state.copyWith(status: PokemonListStatus.failure, failure: failure),
      ),
      (page) => emit(
        state.copyWith(
          status: PokemonListStatus.success,
          items: [...state.items, ...page.items],
          hasMore: page.hasMore,
          isOffline: page.fromCache,
        ),
      ),
    );
  }
}
