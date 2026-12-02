import 'package:codelog/models/models.dart';
import 'package:codelog/screens/screens.dart';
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

  group('AddEditProblemScreen edge cases', () {
    testWidgets('pre-selects initialTopic and supports custom topic dropdown', (
      tester,
    ) async {
      final harness = await createHarness();

      await tester.pumpWidget(
        MaterialApp(
          theme: CodeLogTheme.dark(),
          home: AddEditProblemScreen(
            controller: harness.controller,
            initialTopic: 'Graphs',
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Graphs'), findsOneWidget);

      await tester.enterText(
        find.byKey(const ValueKey<String>('problem_title_field')),
        'Shortest Path',
      );
      await tester.enterText(
        find.byKey(const ValueKey<String>('time_minutes_field')),
        '22',
      );
      await tester.enterText(
        find.byKey(const ValueKey<String>('notes_field')),
        'Dijkstra with priority queue',
      );

      final saveBtn = find.byKey(const ValueKey<String>('save_problem_button'));
      await tester.ensureVisible(saveBtn);
      await tester.pump();
      await tester.tap(saveBtn);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      final saved = harness.controller.allProblems.single;
      expect(saved.topic, 'Graphs');
      expect(saved.timeMinutes, 22);
      expect(saved.notes, 'Dijkstra with priority queue');
    });

    testWidgets('creates custom platform, custom topic, and custom language via dropdowns', (
      tester,
    ) async {
      final harness = await createHarness();

      await tester.pumpWidget(
        MaterialApp(
          theme: CodeLogTheme.dark(),
          home: AddEditProblemScreen(controller: harness.controller),
        ),
      );
      await tester.pump();

      await tester.enterText(
        find.byKey(const ValueKey<String>('problem_title_field')),
        'Custom Problem',
      );

      await tester.tap(
        find.byKey(const ValueKey<String>('platform_dropdown')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      await tester.tap(find.text('Custom').last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      await tester.enterText(
        find.byKey(const ValueKey<String>('custom_platform_field')),
        'AtCoder',
      );
      await tester.pump(const Duration(milliseconds: 200));

      final topicDropdown = find.byKey(const ValueKey<String>('topic_dropdown'));
      await tester.ensureVisible(topicDropdown);
      await tester.pump(const Duration(milliseconds: 200));
      await tester.tap(topicDropdown);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      final topicCustom = find.descendant(
        of: find.byType(Scrollable).last,
        matching: find.text('Custom'),
      );
      await tester.scrollUntilVisible(
        topicCustom,
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.pump();
      await tester.tap(topicCustom);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      await tester.enterText(
        find.byKey(const ValueKey<String>('custom_topic_field')),
        'Fenwick Tree',
      );
      await tester.pump(const Duration(milliseconds: 200));

      final langDropdown = find.byKey(
        const ValueKey<String>('language_dropdown'),
      );
      await tester.ensureVisible(langDropdown);
      await tester.pump(const Duration(milliseconds: 200));
      await tester.tap(langDropdown);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      final langCustom = find.descendant(
        of: find.byType(Scrollable).last,
        matching: find.text('Custom'),
      );
      await tester.scrollUntilVisible(
        langCustom,
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.pump();
      await tester.tap(langCustom);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      await tester.enterText(
        find.byKey(const ValueKey<String>('custom_language_field')),
        'Zig',
      );

      final saveBtn = find.byKey(const ValueKey<String>('save_problem_button'));
      await tester.ensureVisible(saveBtn);
      await tester.pump();
      await tester.tap(saveBtn);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      final saved = harness.controller.allProblems.single;
      expect(saved.platform, 'AtCoder');
      expect(saved.topic, 'Fenwick Tree');
      expect(saved.language, 'Zig');
    });

    testWidgets('Yesterday shortcut shifts solved date back one calendar day', (
      tester,
    ) async {
      final harness = await createHarness();

      await tester.pumpWidget(
        MaterialApp(
          theme: CodeLogTheme.dark(),
          home: AddEditProblemScreen(controller: harness.controller),
        ),
      );
      await tester.pump();

      await tester.enterText(
        find.byKey(const ValueKey<String>('problem_title_field')),
        'Yesterday Problem',
      );
      await tester.pump(const Duration(milliseconds: 200));

      final yesterdayChip = find.byKey(
        const ValueKey<String>('quick_date_yesterday'),
      );
      await tester.ensureVisible(yesterdayChip);
      await tester.pump(const Duration(milliseconds: 200));
      await tester.tap(yesterdayChip);
      await tester.pump();

      final saveBtn = find.byKey(const ValueKey<String>('save_problem_button'));
      await tester.ensureVisible(saveBtn);
      await tester.pump();
      await tester.tap(saveBtn);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      final saved = harness.controller.allProblems.single;
      final now = DateTime.now();
      final yesterday = DateTime(now.year, now.month, now.day - 1);
      expect(saved.solvedAt.year, yesterday.year);
      expect(saved.solvedAt.month, yesterday.month);
      expect(saved.solvedAt.day, yesterday.day);
    });
  });

  group('ProblemsScreen & TopicsScreen edge cases', () {
    testWidgets('ProblemsScreen displays filter chips, deletes chip, and sorts', (
      tester,
    ) async {
      final harness = await createHarness();
      await harness.controller.addProblem(
        Problem(
          title: 'Alpha',
          platform: 'LeetCode',
          topic: 'Arrays',
          difficulty: Difficulty.easy,
          language: 'Python',
          timeMinutes: 30,
          solvedAt: DateTime(2026, 12, 1),
        ),
      );
      await harness.controller.addProblem(
        Problem(
          title: 'Beta',
          platform: 'Codeforces',
          topic: 'Graphs',
          difficulty: Difficulty.hard,
          language: 'C++',
          timeMinutes: 10,
          solvedAt: DateTime(2026, 12, 2),
        ),
      );

      harness.controller.updateFilter(
        const ProblemFilter(topic: 'NonexistentTopic'),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: CodeLogTheme.dark(),
          home: Scaffold(body: ProblemsScreen(controller: harness.controller)),
        ),
      );
      await tester.pump();

      expect(find.text('No matching problems'), findsOneWidget);
      await tester.tap(find.text('Clear Filters'));
      await tester.pump();

      expect(find.text('Alpha'), findsOneWidget);
      expect(find.text('Beta'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey<String>('sort_menu_button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      await tester.tap(find.text('Shortest time'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      expect(
        harness.controller.filteredProblems.map((p) => p.title),
        <String>['Beta', 'Alpha'],
      );
    });

    testWidgets('TopicsScreen switches sort modes and warns on duplicate topic', (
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
          timeMinutes: 10,
          solvedAt: DateTime(2026, 12, 2),
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: CodeLogTheme.dark(),
          home: Scaffold(body: TopicsScreen(controller: harness.controller)),
        ),
      );
      await tester.pump();

      await tester.tap(find.text('Most Solved'));
      await tester.pump();
      expect(find.text('Hashing'), findsOneWidget);

      await tester.tap(find.text('Weakest'));
      await tester.pump();
      expect(find.text('Arrays'), findsOneWidget);

      await tester.tap(find.text('+ Custom'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      await tester.enterText(
        find.byKey(const ValueKey<String>('new_custom_topic_field')),
        'Arrays',
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('save_custom_topic_button')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      expect(find.text('Topic already exists.'), findsOneWidget);
    });
  });

  group('Stats, Settings, and Detail edge cases', () {
    testWidgets('StatsScreen shows No timed entries when all problems are 0m', (
      tester,
    ) async {
      final harness = await createHarness();
      await harness.controller.addProblem(
        Problem(
          title: 'Untimed',
          platform: 'LeetCode',
          topic: 'Arrays',
          difficulty: Difficulty.easy,
          language: 'Dart',
          timeMinutes: 0,
          solvedAt: DateTime(2026, 12, 2),
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: CodeLogTheme.dark(),
          home: Scaffold(body: StatsScreen(controller: harness.controller)),
        ),
      );
      await tester.pump();

      expect(find.text('No timed entries'), findsOneWidget);
      expect(find.text('—'), findsOneWidget);
    });

    testWidgets('SettingsScreen enforces min/max goal bounds and denied permission', (
      tester,
    ) async {
      final harness = await createHarness();
      harness.gateway.permissionGranted = false;
      await harness.controller.updateDailyGoal(1);

      await tester.pumpWidget(
        MaterialApp(
          theme: CodeLogTheme.dark(),
          home: Scaffold(body: SettingsScreen(controller: harness.controller)),
        ),
      );
      await tester.pump();

      final decBtn = tester.widget<IconButton>(
        find.byKey(const ValueKey<String>('decrease_goal_button')),
      );
      expect(decBtn.onPressed, isNull);

      await tester.tap(find.byKey(const ValueKey<String>('reminder_toggle')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(harness.controller.settings.reminderEnabled, isFalse);
      expect(
        find.text(
          'Notification permission denied. Enable notifications in system settings.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('ProblemDetailScreen handles missing id and empty notes cleanly', (
      tester,
    ) async {
      final harness = await createHarness();
      final inserted = await harness.controller.addProblem(
        Problem(
          title: 'Empty Notes',
          platform: 'LeetCode',
          topic: 'Math',
          difficulty: Difficulty.easy,
          language: 'Python',
          timeMinutes: 10,
          solvedAt: DateTime(2026, 12, 2),
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: CodeLogTheme.dark(),
          home: ProblemDetailScreen(
            controller: harness.controller,
            problemId: inserted.id!,
          ),
        ),
      );
      await tester.pump();

      expect(find.text('No notes recorded for this problem.'), findsOneWidget);

      await tester.pumpWidget(
        MaterialApp(
          theme: CodeLogTheme.dark(),
          home: ProblemDetailScreen(
            controller: harness.controller,
            problemId: 99999,
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Problem no longer exists.'), findsOneWidget);
    });
  });
}
