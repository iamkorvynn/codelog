import 'package:codelog/models/app_settings.dart';
import 'package:codelog/services/database_helper.dart';
import 'package:codelog/services/settings_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  group('SettingsRepository', () {
    late DatabaseHelper dbHelper;
    late SettingsRepository repo;

    setUp(() {
      dbHelper = DatabaseHelper(
        databaseFactory: databaseFactoryFfi,
        databasePath: inMemoryDatabasePath,
      );
      repo = SettingsRepository(dbHelper);
    });

    tearDown(() async {
      await dbHelper.close();
    });

    test('returns default settings when table is empty', () async {
      final loaded = await repo.load();
      expect(loaded, equals(const AppSettings()));
    });

    test('persists and reloads updated goal and reminder time', () async {
      const updated = AppSettings(
        dailyGoal: 5,
        reminderEnabled: true,
        reminderHour: 21,
        reminderMinute: 15,
      );
      await repo.save(updated);

      final loaded = await repo.load();
      expect(loaded, equals(updated));
    });

    test('reset restores defaults', () async {
      await repo.save(
        const AppSettings(
          dailyGoal: 8,
          reminderEnabled: true,
          reminderHour: 7,
          reminderMinute: 30,
        ),
      );

      await repo.reset();
      expect(await repo.load(), equals(const AppSettings()));
    });
  });
}
