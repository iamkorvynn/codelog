import 'package:codelog/models/app_settings.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppSettings', () {
    test('defaults to daily goal 2, reminder off at 20:00', () {
      const settings = AppSettings();
      expect(settings.dailyGoal, 2);
      expect(settings.reminderEnabled, isFalse);
      expect(settings.reminderHour, 20);
      expect(settings.reminderMinute, 0);
      expect(settings.formattedReminderTime, '20:00');
    });

    test('formats single-digit hour and minute with zero padding', () {
      const settings = AppSettings(reminderHour: 7, reminderMinute: 5);
      expect(settings.formattedReminderTime, '07:05');
    });

    test('copyWith updates selected fields and keeps equality', () {
      const base = AppSettings();
      final updated = base.copyWith(
        dailyGoal: 4,
        reminderEnabled: true,
        reminderHour: 9,
        reminderMinute: 30,
      );
      expect(updated.dailyGoal, 4);
      expect(updated.reminderEnabled, isTrue);
      expect(updated.formattedReminderTime, '09:30');
      expect(updated, isNot(equals(base)));
    });

    test('validates goal and time bounds via assertions', () {
      expect(() => AppSettings(dailyGoal: 0), throwsAssertionError);
      expect(() => AppSettings(dailyGoal: 51), throwsAssertionError);
      expect(() => AppSettings(reminderHour: 24), throwsAssertionError);
      expect(() => AppSettings(reminderMinute: 60), throwsAssertionError);
    });
  });
}
