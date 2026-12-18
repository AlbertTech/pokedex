import 'package:equatable/equatable.dart';
import 'package:pokedex/core/utils/string_extensions.dart';

/// What one Pokemon card needs. Shared by the list and favorites; the
/// full stats live in the detail feature, so both stay light.
class PokemonSummary extends Equatable {
  const PokemonSummary({
    required this.id,
    required this.name,
    required this.types,
    required this.imageUrl,
  });

  final int id;
  final String name;
  final List<String> types;

  /// Set by the data layer, so the domain doesn't know where images live.
  final String imageUrl;

  String get displayName => name.titleCase;
  String get displayNumber => '#${id.toString().padLeft(3, '0')}';

  @override
  List<Object?> get props => [id, name, types, imageUrl];
}
