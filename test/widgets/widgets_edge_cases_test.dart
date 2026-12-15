import 'package:codelog/models/models.dart';
import 'package:codelog/theme/codelog_theme.dart';
import 'package:codelog/widgets/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

void main() {
  group('Badge and chip edge cases', () {
    testWidgets('PlatformBadge handles long custom platform without overflow', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: CodeLogTheme.dark(),
          home: const Scaffold(
            body: SizedBox(
              width: 120,
              child: PlatformBadge(
                platform: 'VeryLongCustomCompetitiveProgrammingPlatformName',
              ),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('LanguageChip renders custom languages cleanly', (tester) async {
      for (final lang in <String>['TypeScript', 'C++', 'Kotlin', 'Haskell']) {
        await tester.pumpWidget(
          MaterialApp(
            theme: CodeLogTheme.dark(),
            home: Scaffold(body: LanguageChip(language: lang)),
          ),
        );
        expect(find.text(lang), findsOneWidget);
      }
    });
  });

  group('DailyGoalCard edge cases', () {
    testWidgets('uses singular problem when 1 problem remains', (tester) async {
      var settingsTapped = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: CodeLogTheme.dark(),
          home: Scaffold(
            body: DailyGoalCard(
              progress: const DailyGoalProgress(solvedToday: 0, goal: 1),
              onTapSettings: () => settingsTapped = true,
            ),
          ),
        ),
      );

      expect(find.text('1 problem left today'), findsOneWidget);
      await tester.tap(find.byIcon(PhosphorIconsRegular.slidersHorizontal));
      await tester.pump();
      expect(settingsTapped, isTrue);
    });

    testWidgets('shows Goal reached today when solvedToday exceeds goal', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: CodeLogTheme.dark(),
          home: const Scaffold(
            body: DailyGoalCard(
              progress: DailyGoalProgress(solvedToday: 5, goal: 2),
            ),
          ),
        ),
      );

      expect(find.text('5 / 2'), findsOneWidget);
      expect(find.text('Goal reached today'), findsOneWidget);
    });
  });

  group('StreakCalendarGrid & ProblemListTile edge cases', () {
    testWidgets('StreakCalendarGrid renders 28 days with weekday header row', (
      tester,
    ) async {
      final days = List<DayPractice>.generate(
        28,
        (i) => DayPractice(
          day: DateTime(2026, 11, 5 + i),
          problemCount: i % 3,
          isToday: i == 27,
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: CodeLogTheme.dark(),
          home: Scaffold(
            body: SingleChildScrollView(
              child: StreakCalendarGrid(days: days),
            ),
          ),
        ),
      );

      expect(find.byType(GridView), findsOneWidget);
      expect(find.byType(Tooltip), findsNWidgets(28));
    });

    testWidgets('ProblemListTile truncates long titles without layout error', (
      tester,
    ) async {
      final problem = Problem(
        title: 'Find Minimum Time to Finish All Jobs With Maximum Efficiency '
            'and Extended Constraint Handling',
        platform: 'GeeksforGeeks',
        topic: 'Dynamic Programming',
        difficulty: Difficulty.hard,
        language: 'C++',
        timeMinutes: 95,
        solvedAt: DateTime(2026, 12, 2, 14, 0),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: CodeLogTheme.dark(),
          home: Scaffold(body: ProblemListTile(problem: problem)),
        ),
      );

      expect(find.text('1h 35m'), findsOneWidget);
      expect(find.text('Hard'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('Charts, TopicCard, and WeakestTopicsCard edge cases', () {
    testWidgets('DailyBarChart handles empty and all-zero 7-day series', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: CodeLogTheme.dark(),
          home: const Scaffold(body: DailyBarChart(series: <DailyCount>[])),
        ),
      );
      expect(find.byType(Tooltip), findsNothing);

      final zeros = List<DailyCount>.generate(
        7,
        (i) => DailyCount(day: DateTime(2026, 11, 26 + i), count: 0),
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: CodeLogTheme.dark(),
          home: Scaffold(body: DailyBarChart(series: zeros)),
        ),
      );
      expect(find.byType(Tooltip), findsNWidgets(7));
    });

    testWidgets('TopicCard omits Custom chip for built-in zero-count topic', (
      tester,
    ) async {
      const summary = TopicSummary(
        name: 'Binary Search',
        isCustom: false,
        totalSolved: 0,
        easyCount: 0,
        mediumCount: 0,
        hardCount: 0,
        totalMinutes: 0,
        shareOfTotal: 0.0,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: CodeLogTheme.dark(),
          home: const Scaffold(body: TopicCard(summary: summary)),
        ),
      );

      expect(find.text('Binary Search'), findsOneWidget);
      expect(find.text('Custom'), findsNothing);
      expect(find.text('0 solved'), findsOneWidget);
      expect(find.text('E:0'), findsOneWidget);
      expect(find.text('M:0'), findsOneWidget);
      expect(find.text('H:0'), findsOneWidget);
    });

    testWidgets('WeakestTopicsCard shows empty-log hint when hasAnyProblems is false', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: CodeLogTheme.dark(),
          home: const Scaffold(
            body: WeakestTopicsCard(
              hasAnyProblems: false,
              weakestTopics: <TopicSummary>[
                TopicSummary(
                  name: 'Arrays',
                  isCustom: false,
                  totalSolved: 0,
                  easyCount: 0,
                  mediumCount: 0,
                  hardCount: 0,
                  totalMinutes: 0,
                  shareOfTotal: 0.0,
                ),
              ],
            ),
          ),
        ),
      );

      expect(
        find.text('Start logging problems to track topic gaps'),
        findsOneWidget,
      );
    });
  });
}
