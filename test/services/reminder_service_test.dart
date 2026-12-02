import 'package:codelog/models/app_settings.dart';
import 'package:codelog/services/notification_gateway.dart';
import 'package:codelog/services/reminder_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ReminderService', () {
    late FakeNotificationGateway gateway;
    late ReminderService service;

    setUp(() {
      gateway = FakeNotificationGateway();
      service = ReminderService(gateway);
    });

    test('initialize forwards to gateway', () async {
      await service.initialize();
      expect(gateway.initialized, isTrue);
    });

    test('cancels notification when reminderEnabled is false', () async {
      await service.applySettings(
        const AppSettings(reminderEnabled: true, dailyGoal: 2),
      );
      expect(
        gateway.scheduled[ReminderService.dailyReminderNotificationId],
        isNotNull,
      );

      final ok = await service.applySettings(
        const AppSettings(reminderEnabled: false),
      );
      expect(ok, isTrue);
      expect(gateway.scheduled, isEmpty);
      expect(gateway.cancelCalls, 1);
    });

    test('schedules daily reminder with formatted goal message', () async {
      final ok = await service.applySettings(
        const AppSettings(
          dailyGoal: 1,
          reminderEnabled: true,
          reminderHour: 19,
          reminderMinute: 45,
        ),
        requestPermissionIfNeeded: true,
      );

      expect(ok, isTrue);
      final scheduled =
          gateway.scheduled[ReminderService.dailyReminderNotificationId];
      expect(scheduled, isNotNull);
      expect(scheduled!.hour, 19);
      expect(scheduled.minute, 45);
      expect(scheduled.body, contains('1 problem'));
    });

    test('returns false and cancels if permission is denied', () async {
      gateway.permissionGranted = false;

      final ok = await service.applySettings(
        const AppSettings(reminderEnabled: true),
        requestPermissionIfNeeded: true,
      );

      expect(ok, isFalse);
      expect(gateway.scheduled, isEmpty);
      expect(gateway.cancelCalls, 1);
    });
  });
}
