import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/features/daily_pokemon/data/repositories/reminder_repository_impl.dart';
import 'package:pokedex/features/daily_pokemon/domain/entities/reminder_settings.dart';
import 'package:pokedex/features/daily_pokemon/domain/reminder_planner.dart';
import 'package:pokedex/features/daily_pokemon/presentation/cubit/daily_pokemon_cubit.dart';

import '../../helpers/fake_notification_service.dart';
import '../../helpers/in_memory_json_store.dart';

void main() {
  late ReminderRepositoryImpl repository;
  late FakeNotificationService notifications;

  final now = DateTime(2026, 12, 19, 8);

  DailyPokemonCubit build() =>
      DailyPokemonCubit(repository, notifications, now: () => now);

  setUp(() {
    repository = ReminderRepositoryImpl(InMemoryJsonStore());
    notifications = FakeNotificationService();
  });

  blocTest<DailyPokemonCubit, DailyPokemonState>(
    'turning it on schedules a week of reminders and saves the setting',
    build: build,
    act: (cubit) => cubit.setEnabled(enabled: true),
    expect: () => const [
      DailyPokemonState(settings: ReminderSettings(enabled: true)),
    ],
    verify: (_) {
      expect(notifications.scheduled, hasLength(daysScheduledAhead));
      expect(repository.read().enabled, isTrue);
    },
  );

  blocTest<DailyPokemonCubit, DailyPokemonState>(
    'when notifications are blocked, says so and schedules nothing',
    setUp: () => notifications.allowPermission = false,
    build: build,
    act: (cubit) => cubit.setEnabled(enabled: true),
    expect: () => const [DailyPokemonState(permissionDenied: true)],
    verify: (_) {
      expect(notifications.scheduled, isEmpty);
      expect(repository.read().enabled, isFalse);
    },
  );

  blocTest<DailyPokemonCubit, DailyPokemonState>(
    'turning it off cancels the reminders',
    setUp: () => repository.save(const ReminderSettings(enabled: true)),
    build: build,
    act: (cubit) => cubit.setEnabled(enabled: false),
    expect: () => const [DailyPokemonState()],
    verify: (_) => expect(notifications.cancelCalls, 1),
  );

  blocTest<DailyPokemonCubit, DailyPokemonState>(
    'a new time reschedules at that time',
    setUp: () => repository.save(const ReminderSettings(enabled: true)),
    build: build,
    act: (cubit) => cubit.setTime(hour: 20, minute: 15),
    expect: () => const [
      DailyPokemonState(
        settings: ReminderSettings(enabled: true, hour: 20, minute: 15),
      ),
    ],
    verify: (_) => expect(
      notifications.scheduled.first.fireAt,
      DateTime(2026, 12, 19, 20, 15),
    ),
  );

  test('start tops up the schedule only when the reminder is on', () async {
    final off = build();
    await off.start();
    expect(notifications.scheduled, isEmpty);
    await off.close();

    await repository.save(const ReminderSettings(enabled: true));
    final on = build();
    await on.start();
    expect(notifications.scheduled, hasLength(daysScheduledAhead));
    await on.close();
  });

  test("sendTest shows today's Pokemon now", () async {
    final cubit = build();

    await cubit.sendTest();

    expect(notifications.shown.single.pokemonId, pokemonOfTheDay(now));
    await cubit.close();
  });
}
