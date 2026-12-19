import 'package:pokedex/features/daily_pokemon/domain/entities/planned_reminder.dart';

/// How many Pokemon the daily pick chooses from (the National Pokédex).
const pokedexSize = 1025;

/// How many days ahead are scheduled. The app tops this up every time it
/// starts, so the reminders keep going as long as it's opened now and then.
const daysScheduledAhead = 7;

/// The same Pokemon for everyone on a given day, and a different one each
/// day for [pokedexSize] days before it repeats.
int pokemonOfTheDay(DateTime day) {
  final daysSinceEpoch = DateTime.utc(
    day.year,
    day.month,
    day.day,
  ).difference(DateTime.utc(1970)).inDays;
  // 7919 is prime and shares no factor with 1025, so stepping by it visits
  // every number once before repeating.
  return (daysSinceEpoch * 7919) % pokedexSize + 1;
}

/// The next [days] reminders at [hour]:[minute] local time, starting today
/// if that time hasn't passed yet.
List<PlannedReminder> planReminders({
  required DateTime now,
  required int hour,
  required int minute,
  int days = daysScheduledAhead,
}) {
  final reminders = <PlannedReminder>[];
  for (var offset = 0; reminders.length < days; offset++) {
    final fireAt = DateTime(
      now.year,
      now.month,
      now.day + offset,
      hour,
      minute,
    );
    if (!fireAt.isAfter(now)) continue;
    reminders.add(
      PlannedReminder(
        id: reminders.length + 1,
        fireAt: fireAt,
        pokemonId: pokemonOfTheDay(fireAt),
      ),
    );
  }
  return reminders;
}
