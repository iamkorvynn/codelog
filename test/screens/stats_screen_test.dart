import 'package:codelog/models/models.dart';
import 'package:codelog/screens/stats_screen.dart';
import 'package:codelog/services/services.dart';
import 'package:codelog/theme/codelog_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  Future<CodeLogController> createController() async {
    final db = DatabaseHelper(
      databaseFactory: databaseFactoryFfiNoIsolate,
      databasePath: inMemoryDatabasePath,
    );
    final controller = CodeLogController(
      problemRepository: ProblemRepository(db),
      topicRepository: TopicRepository(db),
      settingsRepository: SettingsRepository(db),
      reminderService: ReminderService(FakeNotificationGateway()),
      nowProvider: () => DateTime(2026, 12, 2, 12, 0),
    );
    await controller.initialize();
    addTearDown(db.close);
    return controller;
  }

  group('StatsScreen', () {
    testWidgets('shows empty state when no problems exist', (tester) async {
      final controller = await createController();

      await tester.pumpWidget(
        MaterialApp(
          theme: CodeLogTheme.dark(),
          home: Scaffold(body: StatsScreen(controller: controller)),
        ),
      );
      await tester.pump();

      expect(find.text('No stats yet'), findsOneWidget);
    });

    testWidgets('displays KPIs, breakdowns, and switches between 7d and 30d', (
      tester,
    ) async {
      final controller = await createController();
      await controller.addProblem(
        Problem(
          title: 'Two Sum',
          platform: 'LeetCode',
          topic: 'Hashing',
          difficulty: Difficulty.easy,
          language: 'Python',
          timeMinutes: 20,
          solvedAt: DateTime(2026, 12, 2, 10, 0),
        ),
      );
      await controller.addProblem(
        Problem(
          title: 'Coin Change',
          platform: 'Codeforces',
          topic: 'Dynamic Programming',
          difficulty: Difficulty.medium,
          language: 'Python',
          timeMinutes: 0,
          solvedAt: DateTime(2026, 12, 2, 11, 0),
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: CodeLogTheme.dark(),
          home: Scaffold(body: StatsScreen(controller: controller)),
        ),
      );
      await tester.pump();

      expect(find.text('Total Solved'), findsOneWidget);
      expect(find.text('Python'), findsOneWidget);
      expect(find.text('20.0m'), findsOneWidget);
      expect(find.text('1 timed entry'), findsOneWidget);
      expect(find.text('Solved by Difficulty'), findsOneWidget);
      expect(find.text('2 total'), findsOneWidget);
      expect(find.text('All-time'), findsOneWidget);
      expect(find.text('Best Day'), findsOneWidget);
      expect(find.text('Solved by Platform'), findsOneWidget);
      expect(find.text('Solved by Topic'), findsOneWidget);

      await tester.tap(find.text('30d'));
      await tester.pump();
      expect(find.text('Nov 3'), findsOneWidget);
    });
  });
}
