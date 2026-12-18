part of 'pokemon_list_bloc.dart';

enum PokemonListStatus { initial, loading, success, failure }

class PokemonListState extends Equatable {
  const PokemonListState({
    this.status = PokemonListStatus.initial,
    this.items = const [],
    this.hasMore = true,
    this.failure,
    this.filter = const PokemonFilter(),
    this.isOffline = false,
  });

  final PokemonListStatus status;
  final List<PokemonSummary> items;
  final bool hasMore;
  final Failure? failure;

  /// The search the [items] belong to.
  final PokemonFilter filter;

  /// The last page came from the device because the network failed.
  final bool isOffline;

  /// [failure] is not carried over: it is cleared unless passed again.
  PokemonListState copyWith({
    PokemonListStatus? status,
    List<PokemonSummary>? items,
    bool? hasMore,
    Failure? failure,
    PokemonFilter? filter,
    bool? isOffline,
  }) {
    return PokemonListState(
      status: status ?? this.status,
      items: items ?? this.items,
      hasMore: hasMore ?? this.hasMore,
      failure: failure,
      filter: filter ?? this.filter,
      isOffline: isOffline ?? this.isOffline,
    );
  }

  @override
  List<Object?> get props => [
    status,
    items,
    hasMore,
    failure,
    filter,
    isOffline,
  ];
}
