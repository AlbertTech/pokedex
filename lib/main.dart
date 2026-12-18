import 'package:flutter/material.dart';
import 'package:pokedex/app/app.dart';
import 'package:pokedex/app/di/injection.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureDependencies();
  runApp(const PokedexApp());
}
