import 'package:sqflite/sqflite.dart';

import '../models/app_settings.dart';
import 'database_helper.dart';
import 'database_schema.dart';

/// SQLite key-value repository for user preferences.
class SettingsRepository {
  SettingsRepository(this._dbHelper);

  static const String _keyDailyGoal = 'daily_goal';
  static const String _keyReminderEnabled = 'reminder_enabled';
  static const String _keyReminderHour = 'reminder_hour';
  static const String _keyReminderMinute = 'reminder_minute';

  final DatabaseHelper _dbHelper;

  Future<AppSettings> load() async {
    final db = await _dbHelper.database;
    final rows = await db.query(DatabaseSchema.settingsTable);
    final map = <String, String>{
      for (final row in rows)
        row['key'] as String: row['value'] as String,
    };

    final goal = int.tryParse(map[_keyDailyGoal] ?? '') ??
        AppSettings.defaultDailyGoal;
    final enabled = map[_keyReminderEnabled] == '1';
    final hour = int.tryParse(map[_keyReminderHour] ?? '') ??
        AppSettings.defaultReminderHour;
    final minute = int.tryParse(map[_keyReminderMinute] ?? '') ??
        AppSettings.defaultReminderMinute;

    return AppSettings(
      dailyGoal: goal.clamp(
        AppSettings.minDailyGoal,
        AppSettings.maxDailyGoal,
      ),
      reminderEnabled: enabled,
      reminderHour: hour.clamp(0, 23),
      reminderMinute: minute.clamp(0, 59),
    );
  }

  Future<void> save(AppSettings settings) async {
    final db = await _dbHelper.database;
    await db.transaction((txn) async {
      await _put(txn, _keyDailyGoal, settings.dailyGoal.toString());
      await _put(
        txn,
        _keyReminderEnabled,
        settings.reminderEnabled ? '1' : '0',
      );
      await _put(txn, _keyReminderHour, settings.reminderHour.toString());
      await _put(txn, _keyReminderMinute, settings.reminderMinute.toString());
    });
  }

  Future<void> reset() async {
    final db = await _dbHelper.database;
    await db.delete(DatabaseSchema.settingsTable);
  }

  Future<void> _put(Transaction txn, String key, String value) async {
    await txn.insert(
      DatabaseSchema.settingsTable,
      <String, Object?>{'key': key, 'value': value},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
}
