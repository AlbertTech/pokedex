import 'package:hive_ce/hive_ce.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pokedex/core/storage/json_store.dart';

/// Everything the app saves on the device, one store per kind of data.
class LocalStores {
  const LocalStores({
    required this.favorites,
    required this.pokemonSummaries,
    required this.pokemonDetails,
  });

  /// The Pokemon the user saved.
  final JsonStore favorites;

  /// Every Pokemon card seen online, so the list still works offline.
  final JsonStore pokemonSummaries;

  /// Every detail screen opened online.
  final JsonStore pokemonDetails;

  /// Opens the Hive boxes. Called once in main(), before runApp.
  static Future<LocalStores> openHive() async {
    final directory = await getApplicationDocumentsDirectory();
    Hive.init(directory.path);

    final boxes = await Future.wait([
      Hive.openBox<String>('favorites'),
      Hive.openBox<String>('pokemon_summaries'),
      Hive.openBox<String>('pokemon_details'),
    ]);

    return LocalStores(
      favorites: HiveJsonStore(boxes[0]),
      pokemonSummaries: HiveJsonStore(boxes[1]),
      pokemonDetails: HiveJsonStore(boxes[2]),
    );
  }
}
