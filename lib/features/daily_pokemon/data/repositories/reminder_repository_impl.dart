import 'package:pokedex/core/storage/json_store.dart';
import 'package:pokedex/features/daily_pokemon/domain/entities/reminder_settings.dart';
import 'package:pokedex/features/daily_pokemon/domain/repositories/reminder_repository.dart';

class ReminderRepositoryImpl implements ReminderRepository {
  const ReminderRepositoryImpl(this._store);

  static const _key = 'daily_pokemon';

  final JsonStore _store;

  @override
  ReminderSettings read() {
    final json = _store.read(_key);
    if (json == null) return const ReminderSettings();
    return ReminderSettings(
      enabled: json['enabled'] as bool? ?? false,
      hour: json['hour'] as int? ?? 9,
      minute: json['minute'] as int? ?? 0,
    );
  }

  @override
  Future<void> save(ReminderSettings settings) => _store.write(_key, {
    'enabled': settings.enabled,
    'hour': settings.hour,
    'minute': settings.minute,
  });
}
