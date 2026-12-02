import 'package:codelog/constants/platforms.dart';
import 'package:codelog/constants/topics.dart';
import 'package:codelog/models/models.dart';
import 'package:codelog/theme/codelog_theme.dart';
import 'package:codelog/widgets/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('PlatformBadge & DifficultyBadge matrix', () {
    for (final platform in BuiltInPlatforms.presets) {
      testWidgets('PlatformBadge renders $platform', (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: CodeLogTheme.dark(),
            home: Scaffold(body: PlatformBadge(platform: platform)),
          ),
        );
        expect(find.text(platform), findsOneWidget);
      });
    }

    for (final difficulty in Difficulty.values) {
      testWidgets('DifficultyBadge renders ${difficulty.label} compact and regular', (
        tester,
      ) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: CodeLogTheme.dark(),
            home: Scaffold(
              body: Column(
                children: <Widget>[
                  DifficultyBadge(difficulty: difficulty),
                  DifficultyBadge(difficulty: difficulty, compact: true),
                ],
              ),
            ),
          ),
        );
        expect(find.text(difficulty.label), findsNWidgets(2));
      });
    }
  });

  group('TopicCard & BreakdownBarRow matrix', () {
    for (final topic in BuiltInTopics.all.take(6)) {
      testWidgets('TopicCard renders built-in topic $topic without overflow', (
        tester,
      ) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: CodeLogTheme.dark(),
            home: Scaffold(
              body: SizedBox(
                width: 320,
                child: TopicCard(
                  summary: TopicSummary(
                    name: topic,
                    isCustom: false,
                    totalSolved: 3,
                    easyCount: 1,
                    mediumCount: 1,
                    hardCount: 1,
                    totalMinutes: 65,
                    shareOfTotal: 0.3,
                  ),
                ),
              ),
            ),
          ),
        );
        expect(find.text(topic), findsOneWidget);
        expect(find.text('1h 5m'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }

    for (final ratio in <(int, int, String)>[
      (0, 5, '0 (0%)'),
      (1, 5, '1 (20%)'),
      (3, 5, '3 (60%)'),
      (5, 5, '5 (100%)'),
    ]) {
      testWidgets('BreakdownBarRow renders ${ratio.$3}', (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: CodeLogTheme.dark(),
            home: Scaffold(
              body: BreakdownBarRow(
                label: 'Metric',
                count: ratio.$1,
                total: ratio.$2,
              ),
            ),
          ),
        );
        expect(find.text(ratio.$3), findsOneWidget);
      });
    }
  });

  group('DailyGoalCard & StreakSummaryCard narrow viewport matrix', () {
    for (var solved = 0; solved <= 3; solved++) {
      testWidgets('DailyGoalCard renders $solved/2 cleanly at 320px width', (
        tester,
      ) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: CodeLogTheme.dark(),
            home: Scaffold(
              body: SizedBox(
                width: 320,
                child: DailyGoalCard(
                  progress: DailyGoalProgress(solvedToday: solved, goal: 2),
                ),
              ),
            ),
          ),
        );
        expect(find.text('$solved / 2'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('StatKpiCard & StreakSummaryCard streak states', () {
    for (final streak in <int>[0, 1, 7, 30]) {
      testWidgets('StreakSummaryCard renders $streak-day streak cleanly', (
        tester,
      ) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: CodeLogTheme.dark(),
            home: Scaffold(
              body: SingleChildScrollView(
                child: StreakSummaryCard(
                  streak: StreakSummary(
                    currentStreak: streak,
                    longestStreak: streak + 2,
                    practisedToday: streak > 0,
                    recentDays: List<DayPractice>.generate(
                      7,
                      (i) => DayPractice(
                        day: DateTime(2026, 11, 26 + i),
                        problemCount: streak > 0 && i == 6 ? 1 : 0,
                        isToday: i == 6,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        expect(
          find.text(streak == 1 ? '1 day' : '$streak days'),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      });
    }

    for (final mins in <int>[0, 12, 60, 125]) {
      testWidgets('ProblemListTile renders ${mins}m time state cleanly', (
        tester,
      ) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: CodeLogTheme.dark(),
            home: Scaffold(
              body: SizedBox(
                width: 320,
                child: ProblemListTile(
                  problem: Problem(
                    title: 'Timed Check $mins',
                    platform: 'LeetCode',
                    topic: 'Arrays',
                    difficulty: Difficulty.medium,
                    language: 'Python',
                    timeMinutes: mins,
                    solvedAt: DateTime(2026, 12, 2),
                  ),
                ),
              ),
            ),
          ),
        );
        expect(find.text('Timed Check $mins'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  });
}
