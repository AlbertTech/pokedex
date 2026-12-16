import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/app.dart';
import 'package:pokedex/core/di/injection.dart';

Finder _appBarTitle(String text) =>
    find.descendant(of: find.byType(AppBar), matching: find.text(text));

void main() {
  setUp(configureDependencies);
  tearDown(() => sl.reset());

  testWidgets('starts on the Pokédex tab with four destinations', (
    tester,
  ) async {
    await tester.pumpWidget(const PokedexApp());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationDestination), findsNWidgets(4));
    expect(_appBarTitle('Pokédex'), findsOneWidget);
  });

  testWidgets('switches tab when a destination is tapped', (tester) async {
    await tester.pumpWidget(const PokedexApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Favorites'));
    await tester.pumpAndSettle();

    expect(_appBarTitle('Favorites'), findsOneWidget);
  });
}
