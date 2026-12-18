import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pokedex/features/favorites/domain/repositories/favorites_repository.dart';
import 'package:pokedex/shared/domain/pokemon_summary.dart';

part 'favorites_state.dart';

/// Talks to the repository directly: saving a favorite has no business
/// rules, so a use case would only forward the call.
///
/// The state follows the store, not the button taps: whatever changes the
/// store, this cubit and every screen watching it update.
class FavoritesCubit extends Cubit<FavoritesState> {
  FavoritesCubit(this._repository)
    : super(FavoritesState(_repository.getFavorites())) {
    _subscription = _repository.watchFavorites().listen(
      (items) => emit(FavoritesState(items)),
    );
  }

  final FavoritesRepository _repository;
  late final StreamSubscription<List<PokemonSummary>> _subscription;

  Future<void> toggle(PokemonSummary pokemon) {
    return state.contains(pokemon.id)
        ? _repository.remove(pokemon.id)
        : _repository.add(pokemon);
  }

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}
