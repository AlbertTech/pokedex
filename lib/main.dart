import 'package:flutter/material.dart';
import 'package:pokedex/app.dart';
import 'package:pokedex/core/di/injection.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureDependencies();
  runApp(const PokedexApp());
}
