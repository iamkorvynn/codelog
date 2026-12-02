import 'package:codelog/models/models.dart';
import 'package:codelog/services/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  group('CodeLogController', () {
    late DatabaseHelper dbHelper;
    late FakeNotificationGateway notifications;
    late DateTime currentNow;
    late CodeLogController controller;

    setUp(() async {
      dbHelper = DatabaseHelper(
        databaseFactory: databaseFactoryFfi,
        databasePath: inMemoryDatabasePath,
      );
      notifications = FakeNotificationGateway();
      currentNow = DateTime(2026, 12, 2, 14, 0);
      controller = CodeLogController(
        problemRepository: ProblemRepository(dbHelper),
        topicRepository: TopicRepository(dbHelper),
        settingsRepository: SettingsRepository(dbHelper),
        reminderService: ReminderService(notifications),
        nowProvider: () => currentNow,
      );
      await controller.initialize();
    });

    tearDown(() async {
      await dbHelper.close();
    });

    test('starts completely empty with no demo data', () {
      expect(controller.isInitialized, isTrue);
      expect(controller.isLoading, isFalse);
      expect(controller.allProblems, isEmpty);
      expect(controller.filteredProblems, isEmpty);
      expect(controller.recentProblems, isEmpty);
      expect(controller.customTopics, isEmpty);
      expect(controller.statsSummary.totalSolved, 0);
      expect(controller.streakSummary.currentStreak, 0);
      expect(controller.dailyGoalProgress.solvedToday, 0);
      expect(controller.dailyGoalProgress.goal, 2);
      expect(controller.dailyGoalProgress.isGoalReached, isFalse);
      expect(controller.topicSummaries.length, 15);
      expect(controller.topicSummaries.every((t) => t.totalSolved == 0), isTrue);
    });

    test('recomputes goal, streak, topic counts, and stats on add/edit/delete', () async {
      final p1 = await controller.addProblem(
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
      final p2 = await controller.addProblem(
        Problem(
          title: 'Segment Tree Query',
          platform: 'Codeforces',
          topic: 'Segment Tree',
          difficulty: Difficulty.hard,
          language: 'C++',
          timeMinutes: 45,
          solvedAt: DateTime(2026, 12, 1, 19, 0),
        ),
      );

      expect(controller.allProblems.length, 2);
      expect(controller.customTopics.map((t) => t.name), <String>['Segment Tree']);
      expect(controller.streakSummary.currentStreak, 2);
      expect(controller.statsSummary.totalSolved, 2);
      expect(controller.statsSummary.averageMinutesPerProblem, closeTo(30.0, 0.01));
      expect(controller.dailyGoalProgress.solvedToday, 1);

      // Edit p1 to add a second solve today? No, add another problem today to hit goal=2.
      final p3 = await controller.addProblem(
        Problem(
          title: 'Valid Anagram',
          platform: 'LeetCode',
          topic: 'Hashing',
          difficulty: Difficulty.easy,
          language: 'Python',
          timeMinutes: 0,
          solvedAt: DateTime(2026, 12, 2, 11, 0),
        ),
      );
      expect(controller.dailyGoalProgress.isGoalReached, isTrue);

      // Update p3 time to 25m
      await controller.updateProblem(p3.copyWith(timeMinutes: 25));
      expect(controller.getProblemById(p3.id!)?.timeMinutes, 25);
      expect(controller.statsSummary.totalMinutes, 85);

      // Delete p1 and p3 -> today's count drops back to 0, streak drops to 1
      await controller.deleteProblem(p1.id!);
      await controller.deleteProblem(p3.id!);
      expect(controller.allProblems.length, 1);
      expect(controller.allProblems.first.id, p2.id);
      expect(controller.dailyGoalProgress.solvedToday, 0);
      expect(controller.dailyGoalProgress.isGoalReached, isFalse);
      expect(controller.streakSummary.currentStreak, 1);
      expect(
        controller.topicSummaries
            .firstWhere((t) => t.name == 'Hashing')
            .totalSolved,
        0,
      );
    });
  });
}
