import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:pokedex/core/router/app_routes.dart';
import 'package:pokedex/features/daily_pokemon/domain/entities/planned_reminder.dart';
import 'package:timezone/timezone.dart' as tz;

/// Shows and schedules notifications. Each one carries a deep link to a
/// Pokemon as its payload.
abstract interface class NotificationService {
  /// [onOpen] gets the deep link when the user taps a notification while
  /// the app is running.
  Future<void> initialize({required void Function(String link) onOpen});

  /// The deep link of the notification that launched the app, if any.
  Future<String?> launchLink();

  /// Asks for permission (Android 13+ and iOS). True when allowed.
  Future<bool> requestPermission();

  /// Replaces every scheduled reminder with [reminders].
  Future<void> schedule(List<PlannedReminder> reminders);

  Future<void> cancelAll();

  Future<void> showNow(PlannedReminder reminder);
}

class LocalNotificationService implements NotificationService {
  LocalNotificationService([FlutterLocalNotificationsPlugin? plugin])
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;

  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'daily_pokemon',
      'Pokémon of the day',
      channelDescription: 'A daily reminder with a new Pokémon to meet',
    ),
    iOS: DarwinNotificationDetails(),
  );

  @override
  Future<void> initialize({required void Function(String link) onOpen}) async {
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        // Permission is asked when the user turns the reminder on, not at
        // first launch.
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
      onDidReceiveNotificationResponse: (response) {
        final link = response.payload;
        if (link != null) onOpen(link);
      },
    );
  }

  @override
  Future<String?> launchLink() async {
    final details = await _plugin.getNotificationAppLaunchDetails();
    if (details == null || !details.didNotificationLaunchApp) return null;
    return details.notificationResponse?.payload;
  }

  @override
  Future<bool> requestPermission() async {
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android != null) {
      return await android.requestNotificationsPermission() ?? false;
    }
    final ios = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    return await ios?.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        ) ??
        false;
  }

  @override
  Future<void> schedule(List<PlannedReminder> reminders) async {
    await _plugin.cancelAll();
    for (final reminder in reminders) {
      await _plugin.zonedSchedule(
        id: reminder.id,
        title: 'Pokémon of the day',
        body: _body(reminder),
        // The exact instant, so no time-zone database is needed.
        scheduledDate: tz.TZDateTime.from(reminder.fireAt, tz.UTC),
        notificationDetails: _details,
        // Inexact: no exact-alarm permission needed, and a few minutes
        // late is fine for a daily reminder.
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        payload: AppRoutes.pokemonDetail(reminder.pokemonId),
      );
    }
  }

  @override
  Future<void> cancelAll() => _plugin.cancelAll();

  @override
  Future<void> showNow(PlannedReminder reminder) => _plugin.show(
    id: reminder.id,
    title: 'Pokémon of the day',
    body: _body(reminder),
    notificationDetails: _details,
    payload: AppRoutes.pokemonDetail(reminder.pokemonId),
  );

  static String _body(PlannedReminder reminder) =>
      'Tap to meet Pokémon #${reminder.pokemonId.toString().padLeft(3, '0')}.';
}
