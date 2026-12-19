import 'package:flutter/material.dart';
import 'package:pokedex/app/app.dart';
import 'package:pokedex/app/deep_links.dart';
import 'package:pokedex/app/di/injection.dart';
import 'package:pokedex/app/di/local_stores.dart';
import 'package:pokedex/core/di/service_locator.dart';
import 'package:pokedex/features/daily_pokemon/data/services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  configureDependencies(await LocalStores.openHive());

  // A tapped notification opens its Pokémon, both when the app is already
  // running and when the tap is what started it.
  final notifications = sl<NotificationService>();
  await notifications.initialize(onOpen: openDeepLink);
  final launchLink = await notifications.launchLink();

  runApp(const PokedexApp());
  if (launchLink != null) openDeepLink(launchLink);
}
