import 'package:equatable/equatable.dart';

/// What the user is searching for. An empty filter shows every Pokemon.
class PokemonFilter extends Equatable {
  const PokemonFilter({this.query = '', this.type});

  /// A name or a Pokédex number, trimmed and lower-cased.
  final String query;

  /// A type such as "fire", or null for all types.
  final String? type;

  bool get isEmpty => query.isEmpty && type == null;

  PokemonFilter withQuery(String value) =>
      PokemonFilter(query: value.trim().toLowerCase(), type: type);

  /// Pass null to clear the type.
  PokemonFilter withType(String? value) =>
      PokemonFilter(query: query, type: value);

  @override
  List<Object?> get props => [query, type];
}
