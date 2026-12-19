import 'package:get_it/get_it.dart';
import 'package:pokedex/core/storage/json_store.dart';
import 'package:pokedex/features/daily_pokemon/data/repositories/reminder_repository_impl.dart';
import 'package:pokedex/features/daily_pokemon/data/services/notification_service.dart';
import 'package:pokedex/features/daily_pokemon/domain/repositories/reminder_repository.dart';
import 'package:pokedex/features/daily_pokemon/presentation/cubit/daily_pokemon_cubit.dart';

void registerDailyPokemonDependencies(GetIt sl, {required JsonStore settings}) {
  sl
    ..registerLazySingleton<NotificationService>(LocalNotificationService.new)
    ..registerLazySingleton<ReminderRepository>(
      () => ReminderRepositoryImpl(settings),
    )
    // Factory, but the app creates it once at the root and shares it.
    ..registerFactory(() => DailyPokemonCubit(sl(), sl()));
}
