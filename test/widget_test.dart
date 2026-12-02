import 'package:codelog/app.dart';
import 'package:codelog/services/services.dart';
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

  testWidgets('CodeLogApp launches empty and navigates across all 5 tabs', (
    tester,
  ) async {
    final controller = await createController();

    await tester.pumpWidget(CodeLogApp(controller: controller));
    await tester.pump();

    // Dashboard starts empty
    expect(find.text('CodeLog'), findsOneWidget);
    expect(find.text('0 / 2'), findsOneWidget);
    expect(find.text('Ready when you are'), findsOneWidget);

    // Switch to Problems
    await tester.tap(find.text('Problems'));
    await tester.pump();
    expect(find.text('No problems logged yet'), findsOneWidget);

    // Switch to Topics
    await tester.tap(find.text('Topics'));
    await tester.pump();
    expect(find.text('All Topics (15)'), findsOneWidget);

    // Switch to Stats
    await tester.tap(find.text('Stats'));
    await tester.pump();
    expect(find.text('No stats yet'), findsOneWidget);

    // Switch to Settings
    await tester.tap(find.text('Settings'));
    await tester.pump();
    expect(find.text('Daily Practice Goal'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
  });
}
