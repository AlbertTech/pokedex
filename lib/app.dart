import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:pokedex/core/di/injection.dart';
import 'package:pokedex/core/theme/app_theme.dart';

class PokedexApp extends StatelessWidget {
  const PokedexApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Pokédex',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      // A Settings toggle replaces this in the Polish phase.
      themeMode: ThemeMode.system,
      routerConfig: sl<GoRouter>(),
    );
  }
}
