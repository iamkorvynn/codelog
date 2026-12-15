import 'package:codelog/models/models.dart';
import 'package:codelog/screens/add_edit_problem_screen.dart';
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

  group('AddEditProblemScreen', () {
    testWidgets('validates empty title even when scrolled down to Save button', (
      tester,
    ) async {
      final controller = await createController();
      await tester.pumpWidget(
        MaterialApp(
          theme: CodeLogTheme.dark(),
          home: AddEditProblemScreen(controller: controller),
        ),
      );
      await tester.pump();

      final saveBtn = find.byKey(const ValueKey<String>('save_problem_button'));
      await tester.ensureVisible(saveBtn);
      await tester.pump();
      await tester.tap(saveBtn);
      await tester.pump();

      expect(find.text('Problem title is required'), findsOneWidget);
      expect(controller.allProblems, isEmpty);
    });

    testWidgets('rejects zero or negative time and allows blank optional time', (
      tester,
    ) async {
      final controller = await createController();
      await tester.pumpWidget(
        MaterialApp(
          theme: CodeLogTheme.dark(),
          home: AddEditProblemScreen(controller: controller),
        ),
      );
      await tester.pump();

      await tester.enterText(
        find.byKey(const ValueKey<String>('problem_title_field')),
        'Valid Palindrome',
      );
      await tester.enterText(
        find.byKey(const ValueKey<String>('time_minutes_field')),
        '0',
      );

      final saveBtn = find.byKey(const ValueKey<String>('save_problem_button'));
      await tester.ensureVisible(saveBtn);
      await tester.pump();
      await tester.tap(saveBtn);
      await tester.pump();

      expect(
        find.text('Time taken must be greater than 0 minutes'),
        findsOneWidget,
      );
      expect(controller.allProblems, isEmpty);

      // Clear time -> optional empty stores 0
      await tester.enterText(
        find.byKey(const ValueKey<String>('time_minutes_field')),
        '',
      );
      await tester.ensureVisible(saveBtn);
      await tester.pump();
      await tester.tap(saveBtn);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(controller.allProblems.length, 1);
      expect(controller.allProblems.first.title, 'Valid Palindrome');
      expect(controller.allProblems.first.timeMinutes, 0);
    });

    testWidgets('edits an existing problem with custom platform, topic, and language', (
      tester,
    ) async {
      final controller = await createController();
      final existing = await controller.addProblem(
        Problem(
          title: 'Grid Paths',
          platform: 'AtCoder',
          topic: 'Grid DP',
          difficulty: Difficulty.medium,
          language: 'Zig',
          timeMinutes: 35,
          solvedAt: DateTime(2026, 12, 2, 10, 0),
          notes: 'Initial note',
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: CodeLogTheme.dark(),
          home: AddEditProblemScreen(
            controller: controller,
            existingProblem: existing,
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Edit Problem'), findsOneWidget);
      expect(find.text('EDIT_MODE'), findsOneWidget);
      expect(find.text('AtCoder'), findsOneWidget);
      expect(find.text('Grid DP'), findsOneWidget);
      expect(find.text('Zig'), findsOneWidget);

      await tester.enterText(
        find.byKey(const ValueKey<String>('problem_title_field')),
        'Grid Paths II',
      );
      await tester.enterText(
        find.byKey(const ValueKey<String>('time_minutes_field')),
        '42',
      );

      await tester.tap(find.text('Hard'));
      await tester.pump();

      final saveBtn = find.byKey(const ValueKey<String>('save_problem_button'));
      await tester.ensureVisible(saveBtn);
      await tester.pump();
      await tester.tap(saveBtn);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      final updated = controller.allProblems.first;
      expect(updated.title, 'Grid Paths II');
      expect(updated.difficulty, Difficulty.hard);
      expect(updated.timeMinutes, 42);
      expect(updated.platform, 'AtCoder');
      expect(updated.topic, 'Grid DP');
      expect(updated.language, 'Zig');
    });

    testWidgets('opens date picker dialog and confirms date selection', (
      tester,
    ) async {
      final controller = await createController();

      await tester.pumpWidget(
        MaterialApp(
          theme: CodeLogTheme.dark(),
          home: AddEditProblemScreen(controller: controller),
        ),
      );
      await tester.pump();

      final dateField = find.byKey(const ValueKey<String>('date_picker_field'));
      await tester.ensureVisible(dateField);
      await tester.pump();
      await tester.tap(dateField);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      expect(find.byType(DatePickerDialog), findsOneWidget);
      await tester.tap(find.text('OK'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
    });
  });
}
