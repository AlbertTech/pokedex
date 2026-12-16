import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pokedex/core/constants/api_constants.dart';
import 'package:pokedex/core/error/failures.dart';
import 'package:pokedex/features/pokemon_list/domain/entities/pokemon_summary.dart';
import 'package:pokedex/features/pokemon_list/domain/usecases/get_pokemon_page.dart';

part 'pokemon_list_event.dart';
part 'pokemon_list_state.dart';

class PokemonListBloc extends Bloc<PokemonListEvent, PokemonListState> {
  PokemonListBloc(this._getPokemonPage) : super(const PokemonListState()) {
    // One handler for every event, with droppable(): while a request is
    // running, new events are ignored. Scrolling fires many "next page"
    // events, and this guarantees one request at a time, so pages never
    // load twice or out of order.
    on<PokemonListEvent>(_onEvent, transformer: droppable());
  }

  final GetPokemonPage _getPokemonPage;

  Future<void> _onEvent(
    PokemonListEvent event,
    Emitter<PokemonListState> emit,
  ) {
    return switch (event) {
      PokemonListStarted() || PokemonListRefreshed() => _loadFirstPage(emit),
      PokemonListNextPageRequested() => _loadNextPage(emit),
    };
  }

  Future<void> _loadFirstPage(Emitter<PokemonListState> emit) async {
    emit(state.copyWith(status: PokemonListStatus.loading));

    final result = await _getPokemonPage(
      offset: 0,
      limit: ApiConstants.pageSize,
    );

    result.fold(
      (failure) => emit(
        state.copyWith(status: PokemonListStatus.failure, failure: failure),
      ),
      (page) => emit(
        PokemonListState(
          status: PokemonListStatus.success,
          items: page.items,
          hasMore: page.hasMore,
        ),
      ),
    );
  }

  Future<void> _loadNextPage(Emitter<PokemonListState> emit) async {
    if (!state.hasMore || state.items.isEmpty) return;

    emit(state.copyWith(status: PokemonListStatus.loading));

    final result = await _getPokemonPage(
      offset: state.items.length,
      limit: ApiConstants.pageSize,
    );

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
        ),
      ),
    );
  }
}
