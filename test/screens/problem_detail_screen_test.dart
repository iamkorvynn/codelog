import 'package:codelog/models/models.dart';
import 'package:codelog/screens/add_edit_problem_screen.dart';
import 'package:codelog/screens/problem_detail_screen.dart';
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

  group('ProblemDetailScreen', () {
    testWidgets('displays problem metadata, notes, and navigates to edit screen', (
      tester,
    ) async {
      final controller = await createController();
      final saved = await controller.addProblem(
        Problem(
          title: 'LRU Cache',
          platform: 'LeetCode',
          topic: 'Hashing',
          difficulty: Difficulty.medium,
          language: 'Python',
          timeMinutes: 40,
          solvedAt: DateTime(2026, 12, 2, 9, 0),
          notes: 'OrderedDict / doubly linked list + hashmap',
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: CodeLogTheme.dark(),
          home: ProblemDetailScreen(
            controller: controller,
            problemId: saved.id!,
          ),
        ),
      );
      await tester.pump();

      expect(find.text('LRU Cache'), findsOneWidget);
      expect(find.text('Medium'), findsOneWidget);
      expect(find.text('LeetCode'), findsOneWidget);
      expect(find.text('Python'), findsOneWidget);
      expect(find.text('Hashing'), findsOneWidget);
      expect(find.text('40m'), findsOneWidget);
      expect(
        find.text('OrderedDict / doubly linked list + hashmap'),
        findsOneWidget,
      );
      expect(find.text('approach_notes.md'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey<String>('copy_notes_button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Copied'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.edit_outlined));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.byType(AddEditProblemScreen), findsOneWidget);
    });

    testWidgets('deletes problem after confirmation and recomputes state', (
      tester,
    ) async {
      final controller = await createController();
      final saved = await controller.addProblem(
        Problem(
          title: 'Merge K Lists',
          platform: 'LeetCode',
          topic: 'Linked Lists',
          difficulty: Difficulty.hard,
          language: 'C++',
          timeMinutes: 0,
          solvedAt: DateTime(2026, 12, 2),
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: CodeLogTheme.dark(),
          home: Builder(
            builder: (context) => Scaffold(
              body: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => ProblemDetailScreen(
                        controller: controller,
                        problemId: saved.id!,
                      ),
                    ),
                  );
                },
                child: const Text('Go'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Go'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.text('Not recorded'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.delete_outline_rounded));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Delete Problem'), findsOneWidget);

      await tester.tap(find.text('Delete'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      expect(controller.allProblems, isEmpty);
      expect(controller.statsSummary.totalSolved, 0);
      expect(find.text('Go'), findsOneWidget);
    });
  });
}
