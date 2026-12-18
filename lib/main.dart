import 'package:flutter/material.dart';
import 'package:pokedex/app/app.dart';
import 'package:pokedex/app/di/injection.dart';
import 'package:pokedex/app/di/local_stores.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  configureDependencies(await LocalStores.openHive());
  runApp(const PokedexApp());
}
