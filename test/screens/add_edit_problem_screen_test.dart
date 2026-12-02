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
      databaseFactory: databaseFactoryFfi,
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
  });
}
