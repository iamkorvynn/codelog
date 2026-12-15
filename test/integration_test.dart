import 'package:codelog/app.dart';
import 'package:codelog/models/models.dart';
import 'package:codelog/services/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  Future<({CodeLogController controller, FakeNotificationGateway gateway})>
      createAppHarness() async {
    final db = DatabaseHelper(
      databaseFactory: databaseFactoryFfiNoIsolate,
      databasePath: inMemoryDatabasePath,
    );
    final gateway = FakeNotificationGateway();
    final now = DateTime.now();
    final controller = CodeLogController(
      problemRepository: ProblemRepository(db),
      topicRepository: TopicRepository(db),
      settingsRepository: SettingsRepository(db),
      reminderService: ReminderService(gateway),
      nowProvider: () => DateTime(now.year, now.month, now.day, 12, 0),
    );
    await controller.initialize();
    addTearDown(db.close);
    return (controller: controller, gateway: gateway);
  }

  group('CodeLog end-to-end flows', () {
    testWidgets('logs problem via FAB and reflects across Dashboard, Problems, Topics, and Stats', (
      tester,
    ) async {
      final harness = await createAppHarness();

      await tester.pumpWidget(CodeLogApp(controller: harness.controller));
      await tester.pump();

      await tester.tap(find.byKey(const ValueKey<String>('log_problem_fab')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      await tester.enterText(
        find.byKey(const ValueKey<String>('problem_title_field')),
        'Number of Islands',
      );
      await tester.enterText(
        find.byKey(const ValueKey<String>('time_minutes_field')),
        '30',
      );

      final saveBtn = find.byKey(const ValueKey<String>('save_problem_button'));
      await tester.ensureVisible(saveBtn);
      await tester.pump();
      await tester.tap(saveBtn);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      // Dashboard updated
      expect(find.text('1 / 2'), findsOneWidget);
      expect(find.text('Number of Islands'), findsOneWidget);
      expect(find.text('30m'), findsWidgets);

      // Problems tab
      await tester.tap(find.text('Problems'));
      await tester.pump();
      expect(find.text('Number of Islands'), findsWidgets);

      // Stats tab
      await tester.tap(find.text('Stats'));
      await tester.pump();
      expect(find.text('30.0m'), findsOneWidget);
      expect(find.text('1 timed entry'), findsOneWidget);
    });

    testWidgets('tapping topic in Topics tab switches to filtered Problems tab', (
      tester,
    ) async {
      final harness = await createAppHarness();
      await harness.controller.addProblem(
        Problem(
          title: 'Course Schedule',
          platform: 'LeetCode',
          topic: 'Graphs',
          difficulty: Difficulty.medium,
          language: 'Python',
          timeMinutes: 25,
          solvedAt: DateTime(2026, 12, 2, 10, 0),
        ),
      );
      await harness.controller.addProblem(
        Problem(
          title: 'Two Sum',
          platform: 'LeetCode',
          topic: 'Hashing',
          difficulty: Difficulty.easy,
          language: 'Python',
          timeMinutes: 10,
          solvedAt: DateTime(2026, 12, 2, 11, 0),
        ),
      );

      await tester.pumpWidget(CodeLogApp(controller: harness.controller));
      await tester.pump();

      await tester.tap(find.text('Topics'));
      await tester.pump();
      final graphsFinder = find.text('Graphs').first;
      await tester.ensureVisible(graphsFinder);
      await tester.pump();
      await tester.tap(graphsFinder);
      await tester.pump();

      expect(find.text('Topic: Graphs'), findsOneWidget);
      expect(harness.controller.filteredProblems.length, 1);
      expect(
        harness.controller.filteredProblems.first.title,
        'Course Schedule',
      );
    });

    testWidgets('clearing all data in Settings resets Dashboard and Stats to empty', (
      tester,
    ) async {
      final harness = await createAppHarness();
      await harness.controller.addProblem(
        Problem(
          title: 'Coin Change',
          platform: 'LeetCode',
          topic: 'Dynamic Programming',
          difficulty: Difficulty.medium,
          language: 'C++',
          timeMinutes: 35,
          solvedAt: DateTime(2026, 12, 2, 10, 0),
        ),
      );

      await tester.pumpWidget(CodeLogApp(controller: harness.controller));
      await tester.pump();

      await tester.tap(find.text('Settings'));
      await tester.pump();

      await tester.tap(
        find.byKey(const ValueKey<String>('clear_all_data_tile')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      await tester.tap(find.text('Clear Everything'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      await tester.tap(find.text('Dashboard'));
      await tester.pump();
      expect(find.text('0 / 2'), findsOneWidget);
      expect(find.text('Ready when you are'), findsOneWidget);

      await tester.tap(find.text('Stats'));
      await tester.pump();
      expect(find.text('No stats yet'), findsOneWidget);
    });
  });
}
