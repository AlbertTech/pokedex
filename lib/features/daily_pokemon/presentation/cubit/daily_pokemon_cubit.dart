import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pokedex/features/daily_pokemon/data/services/notification_service.dart';
import 'package:pokedex/features/daily_pokemon/domain/entities/planned_reminder.dart';
import 'package:pokedex/features/daily_pokemon/domain/entities/reminder_settings.dart';
import 'package:pokedex/features/daily_pokemon/domain/reminder_planner.dart';
import 'package:pokedex/features/daily_pokemon/domain/repositories/reminder_repository.dart';

part 'daily_pokemon_state.dart';

class DailyPokemonCubit extends Cubit<DailyPokemonState> {
  DailyPokemonCubit(
    this._repository,
    this._notifications, {
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now,
       super(DailyPokemonState(settings: _repository.read()));

  final ReminderRepository _repository;
  final NotificationService _notifications;

  /// Injectable so tests can fix the date.
  final DateTime Function() _now;

  /// On app start: schedule the next week again, so reminders never run
  /// out while the app is in use.
  Future<void> start() async {
    if (state.settings.enabled) await _reschedule(state.settings);
  }

  Future<void> setEnabled({required bool enabled}) async {
    if (enabled && !await _notifications.requestPermission()) {
      emit(DailyPokemonState(settings: state.settings, permissionDenied: true));
      return;
    }
    await _apply(state.settings.copyWith(enabled: enabled));
  }

  Future<void> setTime({required int hour, required int minute}) =>
      _apply(state.settings.copyWith(hour: hour, minute: minute));

  /// Shows today's reminder right away, so it can be tried without waiting.
  Future<void> sendTest() async {
    if (!await _notifications.requestPermission()) {
      emit(DailyPokemonState(settings: state.settings, permissionDenied: true));
      return;
    }
    final today = _now();
    await _notifications.showNow(
      PlannedReminder(id: 0, fireAt: today, pokemonId: pokemonOfTheDay(today)),
    );
  }

  Future<void> _apply(ReminderSettings settings) async {
    emit(DailyPokemonState(settings: settings));
    await _repository.save(settings);
    if (settings.enabled) {
      await _reschedule(settings);
    } else {
      await _notifications.cancelAll();
    }
  }

  Future<void> _reschedule(ReminderSettings settings) {
    return _notifications.schedule(
      planReminders(now: _now(), hour: settings.hour, minute: settings.minute),
    );
  }
}
