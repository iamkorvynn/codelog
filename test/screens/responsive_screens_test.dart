import 'package:codelog/app.dart';
import 'package:codelog/models/models.dart';
import 'package:codelog/screens/screens.dart';
import 'package:codelog/services/services.dart';
import 'package:codelog/theme/codelog_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  Future<CodeLogController> createPopulatedController() async {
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
    await controller.addProblem(
      Problem(
        title: 'Trapping Rain Water',
        platform: 'LeetCode',
        topic: 'Two Pointers',
        difficulty: Difficulty.hard,
        language: 'C++',
        timeMinutes: 45,
        solvedAt: DateTime(2026, 12, 2, 10, 0),
        notes: 'Two-pointer prefix/suffix max',
      ),
    );
    addTearDown(db.close);
    return controller;
  }

  group('Compact viewport layout checks', () {
    testWidgets('DashboardScreen renders cleanly at 320x640', (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final controller = await createPopulatedController();
      await tester.pumpWidget(
        MaterialApp(
          theme: CodeLogTheme.dark(),
          home: Scaffold(body: DashboardScreen(controller: controller)),
        ),
      );
      await tester.pump();
      expect(find.text('Trapping Rain Water'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('ProblemsScreen renders cleanly at 320x640', (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final controller = await createPopulatedController();
      await tester.pumpWidget(
        MaterialApp(
          theme: CodeLogTheme.dark(),
          home: Scaffold(body: ProblemsScreen(controller: controller)),
        ),
      );
      await tester.pump();
      expect(find.text('Trapping Rain Water'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('TopicsScreen and StatsScreen render cleanly at 320x640', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final controller = await createPopulatedController();
      await tester.pumpWidget(
        MaterialApp(
          theme: CodeLogTheme.dark(),
          home: Scaffold(body: TopicsScreen(controller: controller)),
        ),
      );
      await tester.pump();
      expect(find.text('Two Pointers'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(
        MaterialApp(
          theme: CodeLogTheme.dark(),
          home: Scaffold(body: StatsScreen(controller: controller)),
        ),
      );
      await tester.pump();
      expect(find.text('45.0m'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Settings, Detail, and AddEdit screens render cleanly at 320x640', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final controller = await createPopulatedController();
      await tester.pumpWidget(
        MaterialApp(
          theme: CodeLogTheme.dark(),
          home: Scaffold(body: SettingsScreen(controller: controller)),
        ),
      );
      await tester.pump();
      expect(find.text('Daily Practice Goal'), findsOneWidget);
      expect(tester.takeException(), isNull);

      final id = controller.allProblems.first.id!;
      await tester.pumpWidget(
        MaterialApp(
          theme: CodeLogTheme.dark(),
          home: ProblemDetailScreen(controller: controller, problemId: id),
        ),
      );
      await tester.pump();
      expect(find.text('Trapping Rain Water'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(
        MaterialApp(
          theme: CodeLogTheme.dark(),
          home: AddEditProblemScreen(controller: controller),
        ),
      );
      await tester.pump();
      expect(find.text('Log Problem'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('end-to-end edit and delete from Dashboard updates goal and stats', (
      tester,
    ) async {
      final controller = await createPopulatedController();

      await tester.pumpWidget(CodeLogApp(controller: controller));
      await tester.pump();

      expect(find.text('1 / 2'), findsOneWidget);
      final problemFinder = find.text('Trapping Rain Water');
      await tester.ensureVisible(problemFinder);
      await tester.pump();
      await tester.tap(problemFinder);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      await tester.tap(find.byIcon(PhosphorIconsRegular.pencilSimple));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      await tester.enterText(
        find.byKey(const ValueKey<String>('problem_title_field')),
        'Trapping Rain Water II',
      );
      final saveBtn = find.byKey(const ValueKey<String>('save_problem_button'));
      await tester.ensureVisible(saveBtn);
      await tester.pump();
      await tester.tap(saveBtn);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text('Trapping Rain Water II'), findsOneWidget);

      await tester.tap(find.byIcon(PhosphorIconsRegular.trash));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      await tester.tap(find.text('Delete'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      expect(controller.allProblems, isEmpty);
      expect(find.text('0 / 2'), findsOneWidget);
    });
  });
}
