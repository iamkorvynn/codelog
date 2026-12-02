import '../models/app_settings.dart';
import 'notification_gateway.dart';

/// Coordinates daily practice reminder scheduling with [NotificationGateway].
class ReminderService {
  ReminderService(this._gateway);

  static const int dailyReminderNotificationId = 1001;

  final NotificationGateway _gateway;

  Future<void> initialize() => _gateway.initialize();

  /// Applies [settings] by scheduling or cancelling the daily reminder.
  /// Returns `false` if notification permission was denied when enabling.
  Future<bool> applySettings(
    AppSettings settings, {
    bool requestPermissionIfNeeded = false,
  }) async {
    if (!settings.reminderEnabled) {
      await _gateway.cancel(dailyReminderNotificationId);
      return true;
    }

    if (requestPermissionIfNeeded) {
      final granted = await _gateway.requestPermission();
      if (!granted) {
        await _gateway.cancel(dailyReminderNotificationId);
        return false;
      }
    }

    final noun = settings.dailyGoal == 1 ? 'problem' : 'problems';
    await _gateway.scheduleDaily(
      id: dailyReminderNotificationId,
      title: 'CodeLog Practice Reminder',
      body: 'Keep your streak alive — daily goal: ${settings.dailyGoal} $noun.',
      hour: settings.reminderHour,
      minute: settings.reminderMinute,
    );
    return true;
  }

  Future<void> cancelAll() => _gateway.cancel(dailyReminderNotificationId);
}
