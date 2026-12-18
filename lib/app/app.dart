import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:pokedex/core/di/service_locator.dart';
import 'package:pokedex/core/theme/app_theme.dart';
import 'package:pokedex/features/favorites/presentation/cubit/favorites_cubit.dart';

class PokedexApp extends StatelessWidget {
  const PokedexApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Provided above the router: the Favorites tab and the heart on the
    // detail screen share this one cubit, so they always agree.
    return BlocProvider(
      create: (_) => sl<FavoritesCubit>(),
      child: MaterialApp.router(
        title: 'Pokédex',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.system,
        routerConfig: sl<GoRouter>(),
      ),
    );
  }
}
