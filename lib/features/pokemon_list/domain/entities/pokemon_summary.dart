import 'package:equatable/equatable.dart';
import 'package:pokedex/core/constants/api_constants.dart';
import 'package:pokedex/core/utils/string_extensions.dart';

/// What one card in the list needs. The full stats live in the detail
/// feature, so the list stays light.
class PokemonSummary extends Equatable {
  const PokemonSummary({
    required this.id,
    required this.name,
    required this.types,
  });

  final int id;
  final String name;
  final List<String> types;

  String get displayName => name.titleCase;
  String get displayNumber => '#${id.toString().padLeft(3, '0')}';
  String get imageUrl => ApiConstants.artworkUrl(id);

  @override
  List<Object?> get props => [id, name, types];
}
