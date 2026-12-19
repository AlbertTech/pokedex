import 'package:pokedex/features/daily_pokemon/domain/entities/reminder_settings.dart';

abstract interface class ReminderRepository {
  ReminderSettings read();

  Future<void> save(ReminderSettings settings);
}
