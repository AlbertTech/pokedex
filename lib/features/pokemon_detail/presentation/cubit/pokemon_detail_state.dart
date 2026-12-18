part of 'pokemon_detail_cubit.dart';

sealed class PokemonDetailState extends Equatable {
  const PokemonDetailState();

  @override
  List<Object?> get props => [];
}

final class PokemonDetailLoading extends PokemonDetailState {
  const PokemonDetailLoading();
}

final class PokemonDetailLoaded extends PokemonDetailState {
  const PokemonDetailLoaded(this.detail);

  final PokemonDetail detail;

  @override
  List<Object?> get props => [detail];
}

final class PokemonDetailError extends PokemonDetailState {
  const PokemonDetailError(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}
