part of 'pokemon_list_bloc.dart';

sealed class PokemonListEvent extends Equatable {
  const PokemonListEvent();

  @override
  List<Object?> get props => [];
}

/// Events that load a page. They share one handler, so only one page
/// request runs at a time.
sealed class PokemonListPagingEvent extends PokemonListEvent {
  const PokemonListPagingEvent();
}

/// First load, and retry from the full-screen error.
final class PokemonListStarted extends PokemonListPagingEvent {
  const PokemonListStarted();
}

/// Pull to refresh.
final class PokemonListRefreshed extends PokemonListPagingEvent {
  const PokemonListRefreshed();
}

/// User scrolled near the bottom, or tapped Retry on the footer.
final class PokemonListNextPageRequested extends PokemonListPagingEvent {
  const PokemonListNextPageRequested();
}

/// Text in the search box changed.
final class PokemonListQueryChanged extends PokemonListEvent {
  const PokemonListQueryChanged(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

/// A type chip was tapped. Null clears the type filter.
final class PokemonListTypeSelected extends PokemonListEvent {
  const PokemonListTypeSelected(this.type);

  final String? type;

  @override
  List<Object?> get props => [type];
}
