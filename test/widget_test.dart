import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:pokedex/app/app.dart';
import 'package:pokedex/app/di/injection.dart';
import 'package:pokedex/app/di/local_stores.dart';
import 'package:pokedex/core/di/service_locator.dart';
import 'package:pokedex/core/error/failures.dart';
import 'package:pokedex/features/auth/data/datasources/session_storage.dart';
import 'package:pokedex/features/daily_pokemon/data/services/notification_service.dart';
import 'package:pokedex/features/dashboard/domain/entities/team_stats.dart';
import 'package:pokedex/features/dashboard/domain/entities/type_count.dart';
import 'package:pokedex/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:pokedex/features/pokemon_list/domain/entities/pokemon_filter.dart';
import 'package:pokedex/features/pokemon_list/domain/entities/pokemon_page.dart';
import 'package:pokedex/features/pokemon_list/domain/repositories/pokemon_list_repository.dart';

import 'helpers/fake_notification_service.dart';
import 'helpers/in_memory_json_store.dart';
import 'helpers/in_memory_session_storage.dart';

class _EmptyPokemonListRepository implements PokemonListRepository {
  @override
  Future<Either<Failure, PokemonPage>> getPage({
    required int offset,
    required int limit,
    PokemonFilter filter = const PokemonFilter(),
  }) async => const Right(PokemonPage(items: [], hasMore: false));
}

class _FakeDashboardRepository implements DashboardRepository {
  @override
  Future<Either<Failure, List<TypeCount>>> getTypeCounts() async =>
      const Right([TypeCount(type: 'water', count: 150)]);

  @override
  Future<Either<Failure, TeamStats>> getTeamStats(List<int> ids) async =>
      const Right(TeamStats());
}

Finder _appBarTitle(String text) =>
    find.descendant(of: find.byType(AppBar), matching: find.text(text));

void main() {
  setUp(() {
    configureDependencies(
      LocalStores(
        favorites: InMemoryJsonStore(),
        pokemonSummaries: InMemoryJsonStore(),
        pokemonDetails: InMemoryJsonStore(),
        settings: InMemoryJsonStore(),
      ),
    );
    sl
      ..unregister<NotificationService>()
      ..registerLazySingleton<NotificationService>(FakeNotificationService.new)
      ..unregister<SessionStorage>()
      ..registerLazySingleton<SessionStorage>(InMemorySessionStorage.new)
      ..unregister<DashboardRepository>()
      ..registerLazySingleton<DashboardRepository>(_FakeDashboardRepository.new)
      ..unregister<PokemonListRepository>()
      ..registerLazySingleton<PokemonListRepository>(
        _EmptyPokemonListRepository.new,
      );
  });
  tearDown(() => sl.reset());

  testWidgets('starts on the Pokédex tab with four destinations', (
    tester,
  ) async {
    await tester.pumpWidget(const PokedexApp());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationDestination), findsNWidgets(4));
    expect(_appBarTitle('Pokédex'), findsOneWidget);
    expect(find.text('No Pokémon found.'), findsOneWidget);
  });

  testWidgets('switches tab when a destination is tapped', (tester) async {
    await tester.pumpWidget(const PokedexApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Favorites'));
    await tester.pumpAndSettle();

    expect(_appBarTitle('Favorites'), findsOneWidget);
    expect(find.textContaining('No favorites yet.'), findsOneWidget);
  });

  testWidgets('says so when a search finds nothing', (tester) async {
    await tester.pumpWidget(const PokedexApp());
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'missingno');
    // Let the search debounce run out.
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    expect(find.text('No Pokémon match your search.'), findsOneWidget);
  });

  testWidgets('the theme setting changes the app theme', (tester) async {
    await tester.pumpWidget(const PokedexApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.dark);
  });

  testWidgets('the dashboard asks for favorites when there are none', (
    tester,
  ) async {
    await tester.pumpWidget(const PokedexApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Dashboard'));
    await tester.pumpAndSettle();

    expect(_appBarTitle('Dashboard'), findsOneWidget);
    expect(find.text('0/18'), findsOneWidget);
    expect(
      find.text('Tap the heart on a Pokémon to add it to your team.'),
      findsOneWidget,
    );
  });

  testWidgets('sign-in checks for empty fields', (tester) async {
    await tester.pumpWidget(const PokedexApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();

    expect(find.text('Enter your username.'), findsOneWidget);
    expect(find.text('Enter your password.'), findsOneWidget);
  });

  testWidgets('settings offers the daily Pokémon reminder', (tester) async {
    await tester.pumpWidget(const PokedexApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();

    expect(find.text('Pokémon of the day'), findsOneWidget);
    expect(find.text('Send a test notification'), findsOneWidget);
  });
}
