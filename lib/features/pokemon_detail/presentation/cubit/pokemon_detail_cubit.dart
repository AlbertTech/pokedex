import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pokedex/core/error/failures.dart';
import 'package:pokedex/features/pokemon_detail/domain/entities/pokemon_detail.dart';
import 'package:pokedex/features/pokemon_detail/domain/usecases/get_pokemon_detail.dart';

part 'pokemon_detail_state.dart';

/// A Cubit, not a Bloc: this screen has a single action (load), so events
/// and transformers would add ceremony without adding anything.
class PokemonDetailCubit extends Cubit<PokemonDetailState> {
  PokemonDetailCubit(this._getDetail) : super(const PokemonDetailLoading());

  final GetPokemonDetail _getDetail;

  Future<void> load(int id) async {
    emit(const PokemonDetailLoading());
    final result = await _getDetail(id);
    if (isClosed) return;
    emit(result.fold(PokemonDetailError.new, PokemonDetailLoaded.new));
  }
}
