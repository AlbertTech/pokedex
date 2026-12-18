import 'package:pokedex/features/pokemon_list/data/models/pokemon_page_model.dart';

/// Searches the full Pokemon list.
///
/// - A number ("25" or "#025") matches that Pokédex number exactly.
/// - Text matches part of the name; names that start with it come first,
///   so "pi" lists Pikachu before Spinda.
/// - Spaces count as hyphens, so "mr mime" finds "mr-mime".
/// - [allowedIds], when given, keeps only those Pokemon (the type filter).
List<NamedResourceModel> filterIndex(
  List<NamedResourceModel> index, {
  required String query,
  Set<int>? allowedIds,
}) {
  final number = int.tryParse(query.replaceFirst('#', ''));
  final name = query.replaceAll(' ', '-');

  final startsWith = <NamedResourceModel>[];
  final contains = <NamedResourceModel>[];

  for (final entry in index) {
    if (allowedIds != null && !allowedIds.contains(entry.id)) {
      continue;
    }
    if (number != null) {
      if (entry.id == number) {
        startsWith.add(entry);
      }
    } else if (name.isEmpty || entry.name.startsWith(name)) {
      startsWith.add(entry);
    } else if (entry.name.contains(name)) {
      contains.add(entry);
    }
  }

  return [...startsWith, ...contains];
}
