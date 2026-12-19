import 'package:pokedex/features/daily_pokemon/data/services/notification_service.dart';
import 'package:pokedex/features/daily_pokemon/domain/entities/planned_reminder.dart';

/// Records what the app asked for; the notification plugin isn't available
/// in tests.
class FakeNotificationService implements NotificationService {
  bool allowPermission = true;
  List<PlannedReminder> scheduled = [];
  final shown = <PlannedReminder>[];
  int cancelCalls = 0;

  @override
  Future<void> initialize({required void Function(String link) onOpen}) async {}

  @override
  Future<String?> launchLink() async => null;

  @override
  Future<bool> requestPermission() async => allowPermission;

  @override
  Future<void> schedule(List<PlannedReminder> reminders) async {
    scheduled = reminders;
  }

  @override
  Future<void> cancelAll() async {
    cancelCalls++;
    scheduled = [];
  }

  @override
  Future<void> showNow(PlannedReminder reminder) async => shown.add(reminder);
}
