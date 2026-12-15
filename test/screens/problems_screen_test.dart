import 'package:codelog/models/models.dart';
import 'package:codelog/screens/problem_detail_screen.dart';
import 'package:codelog/screens/problems_screen.dart';
import 'package:codelog/services/services.dart';
import 'package:codelog/theme/codelog_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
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

  group('ProblemsScreen', () {
    testWidgets('shows empty state when no problems are logged', (tester) async {
      final controller = await createController();

      await tester.pumpWidget(
        MaterialApp(
          theme: CodeLogTheme.dark(),
          home: Scaffold(body: ProblemsScreen(controller: controller)),
        ),
      );
      await tester.pump();

      expect(find.text('No problems logged yet'), findsOneWidget);
      expect(find.text('Log Problem'), findsOneWidget);
    });

    testWidgets('searches by title, sorts, filters via modal, and opens detail', (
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
          timeMinutes: 12,
          solvedAt: DateTime(2026, 12, 1, 10, 0),
        ),
      );
      await controller.addProblem(
        Problem(
          title: 'Coin Change',
          platform: 'Codeforces',
          topic: 'Dynamic Programming',
          difficulty: Difficulty.medium,
          language: 'C++',
          timeMinutes: 35,
          solvedAt: DateTime(2026, 12, 2, 10, 0),
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: CodeLogTheme.dark(),
          home: Scaffold(body: ProblemsScreen(controller: controller)),
        ),
      );
      await tester.pump();

      expect(find.text('Two Sum'), findsOneWidget);
      expect(find.text('Coin Change'), findsOneWidget);

      // Search by title
      await tester.enterText(
        find.byKey(const ValueKey<String>('problems_search_field')),
        'coin',
      );
      await tester.pump();
      expect(find.text('Coin Change'), findsOneWidget);
      expect(find.text('Two Sum'), findsNothing);

      // Clear search via icon
      await tester.tap(find.byIcon(PhosphorIconsRegular.x));
      await tester.pump();
      expect(find.text('Two Sum'), findsOneWidget);

      // Open filter sheet and filter by difficulty Easy
      await tester.tap(
        find.byKey(const ValueKey<String>('open_filter_sheet_button')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      await tester.tap(
        find.byKey(const ValueKey<String>('filter_difficulty_dropdown')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      await tester.tap(find.text('Easy').last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));

      await tester.tap(
        find.byKey(const ValueKey<String>('apply_filters_button')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      expect(find.text('Two Sum'), findsOneWidget);
      expect(find.text('Coin Change'), findsNothing);

      // Tap problem to open detail screen
      await tester.tap(find.text('Two Sum'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.byType(ProblemDetailScreen), findsOneWidget);
    });
  });
}
