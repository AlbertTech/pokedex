import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:pokedex/core/di/service_locator.dart';
import 'package:pokedex/core/theme/app_theme.dart';
import 'package:pokedex/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:pokedex/features/daily_pokemon/presentation/cubit/daily_pokemon_cubit.dart';
import 'package:pokedex/features/favorites/presentation/cubit/favorites_cubit.dart';
import 'package:pokedex/features/settings/domain/entities/app_theme_mode.dart';
import 'package:pokedex/features/settings/presentation/cubit/settings_cubit.dart';

class PokedexApp extends StatelessWidget {
  const PokedexApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Provided above the router, so every tab shares the same instances:
    // the heart on the detail screen and the Favorites tab always agree,
    // and MaterialApp can read the theme setting.
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<FavoritesCubit>()),
        BlocProvider(create: (_) => sl<SettingsCubit>()),
        BlocProvider(create: (_) => sl<AuthCubit>()..restore()),
        BlocProvider(create: (_) => sl<DailyPokemonCubit>()..start()),
      ],
      // Rebuilds only when the theme changes, not when the offline count does.
      child: BlocSelector<SettingsCubit, SettingsState, AppThemeMode>(
        selector: (state) => state.themeMode,
        builder: (context, themeMode) => MaterialApp.router(
          title: 'Pokédex',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: _toThemeMode(themeMode),
          routerConfig: sl<GoRouter>(),
        ),
      ),
    );
  }

  static ThemeMode _toThemeMode(AppThemeMode mode) => switch (mode) {
    AppThemeMode.system => ThemeMode.system,
    AppThemeMode.light => ThemeMode.light,
    AppThemeMode.dark => ThemeMode.dark,
  };
}
