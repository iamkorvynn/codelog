import 'package:codelog/models/models.dart';
import 'package:codelog/screens/settings_screen.dart';
import 'package:codelog/services/services.dart';
import 'package:codelog/theme/codelog_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  Future<({CodeLogController controller, FakeNotificationGateway gateway})>
      createHarness() async {
    final db = DatabaseHelper(
      databaseFactory: databaseFactoryFfiNoIsolate,
      databasePath: inMemoryDatabasePath,
    );
    final gateway = FakeNotificationGateway();
    final controller = CodeLogController(
      problemRepository: ProblemRepository(db),
      topicRepository: TopicRepository(db),
      settingsRepository: SettingsRepository(db),
      reminderService: ReminderService(gateway),
      nowProvider: () => DateTime(2026, 12, 2, 12, 0),
    );
    await controller.initialize();
    addTearDown(db.close);
    return (controller: controller, gateway: gateway);
  }

  group('SettingsScreen', () {
    testWidgets('updates daily goal via stepper buttons and dialog', (
      tester,
    ) async {
      final harness = await createHarness();

      await tester.pumpWidget(
        MaterialApp(
          theme: CodeLogTheme.dark(),
          home: Scaffold(body: SettingsScreen(controller: harness.controller)),
        ),
      );
      await tester.pump();

      expect(find.text('2 / day'), findsOneWidget);
      expect(find.text('Dark only'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey<String>('increase_goal_button')));
      await tester.pump();
      expect(find.text('3 / day'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey<String>('decrease_goal_button')));
      await tester.pump();
      expect(find.text('2 / day'), findsOneWidget);
      expect(find.text('Dark only'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey<String>('edit_goal_tap')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      await tester.enterText(
        find.byKey(const ValueKey<String>('daily_goal_input')),
        '7',
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('save_daily_goal_button')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      expect(harness.controller.settings.dailyGoal, 7);
      expect(find.text('7 / day'), findsOneWidget);
    });

    testWidgets('toggles daily reminder and clears all data with confirmation', (
      tester,
    ) async {
      final harness = await createHarness();
      await harness.controller.addProblem(
        Problem(
          title: 'Two Sum',
          platform: 'LeetCode',
          topic: 'Hashing',
          difficulty: Difficulty.easy,
          language: 'Python',
          timeMinutes: 15,
          solvedAt: DateTime(2026, 12, 2),
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: CodeLogTheme.dark(),
          home: Scaffold(body: SettingsScreen(controller: harness.controller)),
        ),
      );
      await tester.pump();

      await tester.tap(find.byKey(const ValueKey<String>('reminder_toggle')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(harness.controller.settings.reminderEnabled, isTrue);
      expect(
        harness.gateway.scheduled[ReminderService.dailyReminderNotificationId],
        isNotNull,
      );

      await tester.tap(find.byKey(const ValueKey<String>('clear_all_data_tile')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Clear All Data'), findsAtLeastNWidgets(1));

      await tester.tap(find.text('Clear Everything'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      expect(harness.controller.allProblems, isEmpty);
      expect(harness.controller.settings.reminderEnabled, isFalse);
      expect(harness.gateway.scheduled, isEmpty);
    });

    testWidgets('opens time picker dialog from reminder time tile', (
      tester,
    ) async {
      final harness = await createHarness();
      await harness.controller.updateReminder(
        enabled: true,
        hour: 20,
        minute: 0,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: CodeLogTheme.dark(),
          home: Scaffold(body: SettingsScreen(controller: harness.controller)),
        ),
      );
      await tester.pump();

      expect(find.text('20:00'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey<String>('reminder_time_tile')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      expect(find.byType(TimePickerDialog), findsOneWidget);
      await tester.tap(find.text('OK'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      expect(harness.controller.settings.reminderHour, 20);
    });
  });
}
