import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/features/daily_pokemon/domain/reminder_planner.dart';

void main() {
  group('pokemonOfTheDay', () {
    test('is the same all day and always a valid Pokédex number', () {
      final morning = pokemonOfTheDay(DateTime(2026, 12, 19, 1));
      final night = pokemonOfTheDay(DateTime(2026, 12, 19, 23));

      expect(morning, night);
      expect(morning, inInclusiveRange(1, pokedexSize));
    });

    test('changes from one day to the next', () {
      expect(
        pokemonOfTheDay(DateTime(2026, 12, 19)),
        isNot(pokemonOfTheDay(DateTime(2026, 12, 20))),
      );
    });

    test('does not repeat within a full cycle', () {
      final start = DateTime(2026);
      final picks = {
        for (var day = 0; day < pokedexSize; day++)
          pokemonOfTheDay(start.add(Duration(days: day))),
      };

      expect(picks, hasLength(pokedexSize));
    });
  });

  group('planReminders', () {
    test('starts today when the time has not passed yet', () {
      final reminders = planReminders(
        now: DateTime(2026, 12, 19, 8),
        hour: 9,
        minute: 0,
      );

      expect(reminders, hasLength(daysScheduledAhead));
      expect(reminders.first.fireAt, DateTime(2026, 12, 19, 9));
      expect(reminders.last.fireAt, DateTime(2026, 12, 25, 9));
      expect(reminders.map((reminder) => reminder.id), [1, 2, 3, 4, 5, 6, 7]);
    });

    test('starts tomorrow when the time has passed', () {
      final reminders = planReminders(
        now: DateTime(2026, 12, 19, 10),
        hour: 9,
        minute: 0,
        days: 2,
      );

      expect(reminders.map((reminder) => reminder.fireAt), [
        DateTime(2026, 12, 20, 9),
        DateTime(2026, 12, 21, 9),
      ]);
    });

    test("each reminder opens that day's Pokemon", () {
      final reminder = planReminders(
        now: DateTime(2026, 12, 19, 8),
        hour: 9,
        minute: 30,
        days: 1,
      ).single;

      expect(reminder.pokemonId, pokemonOfTheDay(DateTime(2026, 12, 19)));
    });
  });
}
