import 'package:codelog/models/models.dart';
import 'package:codelog/screens/dashboard_screen.dart';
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

  group('DashboardScreen', () {
    testWidgets('shows empty state with zero totals when no problems exist', (
      tester,
    ) async {
      final controller = await createController();

      await tester.pumpWidget(
        MaterialApp(
          theme: CodeLogTheme.dark(),
          home: Scaffold(body: DashboardScreen(controller: controller)),
        ),
      );
      await tester.pump();

      expect(find.text('0 / 2'), findsOneWidget);
      expect(find.text('Ready when you are'), findsOneWidget);
      expect(find.text('Goal reached today'), findsNothing);
    });

    testWidgets('shows goal-reached banner, streak, and recent problems', (
      tester,
    ) async {
      final controller = await createController();
      var viewedAll = false;

      await controller.addProblem(
        Problem(
          title: 'Two Sum',
          platform: 'LeetCode',
          topic: 'Hashing',
          difficulty: Difficulty.easy,
          language: 'Python',
          timeMinutes: 15,
          solvedAt: DateTime(2026, 12, 2, 10, 0),
        ),
      );
      await controller.addProblem(
        Problem(
          title: 'Valid Anagram',
          platform: 'LeetCode',
          topic: 'Strings',
          difficulty: Difficulty.easy,
          language: 'Python',
          timeMinutes: 10,
          solvedAt: DateTime(2026, 12, 2, 11, 0),
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: CodeLogTheme.dark(),
          home: Scaffold(
            body: DashboardScreen(
              controller: controller,
              onViewAllProblems: () => viewedAll = true,
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('2 / 2'), findsOneWidget);
      expect(find.text('Goal reached today'), findsOneWidget);
      expect(find.text('25m'), findsOneWidget);
      expect(find.text('Two Sum'), findsOneWidget);
      expect(find.text('Valid Anagram'), findsOneWidget);

      final viewAllFinder = find.text('View all');
      await tester.ensureVisible(viewAllFinder);
      await tester.pump();
      await tester.tap(viewAllFinder);
      await tester.pump();
      expect(viewedAll, isTrue);
    });
  });
}
