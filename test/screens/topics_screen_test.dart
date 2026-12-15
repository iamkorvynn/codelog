import 'package:codelog/models/models.dart';
import 'package:codelog/screens/topics_screen.dart';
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

  group('TopicsScreen', () {
    testWidgets('displays weakest topics and all 15 built-in topics', (
      tester,
    ) async {
      final controller = await createController();
      await controller.addProblem(
        Problem(
          title: 'Two Sum',
          platform: 'LeetCode',
          topic: 'Arrays',
          difficulty: Difficulty.easy,
          language: 'Python',
          timeMinutes: 15,
          solvedAt: DateTime(2026, 12, 2),
        ),
      );

      String? selectedTopic;
      await tester.pumpWidget(
        MaterialApp(
          theme: CodeLogTheme.dark(),
          home: Scaffold(
            body: TopicsScreen(
              controller: controller,
              onFilterByTopic: (topic) => selectedTopic = topic,
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Weakest Topics — Practise Next'), findsOneWidget);
      expect(find.text('Practice next'), findsWidgets);
      expect(find.text('All Topics (15)'), findsOneWidget);
      expect(find.text('Arrays'), findsOneWidget);
      expect(find.text('1 solved'), findsOneWidget);
      expect(find.text('15m'), findsOneWidget);

      await tester.tap(find.text('Arrays'));
      await tester.pump();
      expect(selectedTopic, 'Arrays');
    });

    testWidgets('adds a custom topic from the dialog', (tester) async {
      final controller = await createController();

      await tester.pumpWidget(
        MaterialApp(
          theme: CodeLogTheme.dark(),
          home: Scaffold(body: TopicsScreen(controller: controller)),
        ),
      );
      await tester.pump();

      await tester.tap(find.text('+ Custom'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      await tester.enterText(
        find.byKey(const ValueKey<String>('new_custom_topic_field')),
        'Trie',
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('save_custom_topic_button')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      expect(controller.customTopics.map((t) => t.name), <String>['Trie']);
      expect(find.text('All Topics (16)'), findsOneWidget);

      final deleteIcon = find.byIcon(Icons.delete_outline_rounded);
      await tester.ensureVisible(deleteIcon);
      await tester.pump();
      await tester.tap(deleteIcon);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Delete Custom Topic'), findsOneWidget);

      await tester.tap(find.text('Delete'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      expect(controller.customTopics, isEmpty);
      expect(find.text('All Topics (15)'), findsOneWidget);
    });
  });
}
