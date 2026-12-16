part of 'pokemon_list_bloc.dart';

sealed class PokemonListEvent extends Equatable {
  const PokemonListEvent();

  @override
  List<Object?> get props => [];
}

/// First load, and retry from the full-screen error.
final class PokemonListStarted extends PokemonListEvent {
  const PokemonListStarted();
}

/// Pull to refresh.
final class PokemonListRefreshed extends PokemonListEvent {
  const PokemonListRefreshed();
}

/// User scrolled near the bottom, or tapped Retry on the footer.
final class PokemonListNextPageRequested extends PokemonListEvent {
  const PokemonListNextPageRequested();
}
