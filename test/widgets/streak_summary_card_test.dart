import 'package:codelog/models/streak_summary.dart';
import 'package:codelog/theme/codelog_theme.dart';
import 'package:codelog/widgets/streak_calendar_grid.dart';
import 'package:codelog/widgets/streak_summary_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('StreakSummaryCard', () {
    testWidgets('displays current and longest streaks and calendar grid', (
      tester,
    ) async {
      final summary = StreakSummary(
        currentStreak: 3,
        longestStreak: 7,
        practisedToday: true,
        recentDays: List<DayPractice>.generate(
          7,
          (i) => DayPractice(
            day: DateTime(2026, 11, 26 + i),
            problemCount: i >= 4 ? 1 : 0,
            isToday: i == 6,
          ),
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: CodeLogTheme.dark(),
          home: Scaffold(
            body: SingleChildScrollView(
              child: StreakSummaryCard(streak: summary),
            ),
          ),
        ),
      );

      expect(find.text('Practice Streak'), findsOneWidget);
      expect(find.text('3 days'), findsOneWidget);
      expect(find.text('7 days'), findsOneWidget);
      expect(find.byType(StreakCalendarGrid), findsOneWidget);
    });
  });
}
