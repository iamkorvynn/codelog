import 'package:codelog/models/daily_goal_progress.dart';
import 'package:codelog/theme/codelog_theme.dart';
import 'package:codelog/widgets/daily_goal_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('DailyGoalCard', () {
    testWidgets('shows remaining count when goal is not yet reached', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: CodeLogTheme.dark(),
          home: const Scaffold(
            body: DailyGoalCard(
              progress: DailyGoalProgress(solvedToday: 1, goal: 3),
            ),
          ),
        ),
      );

      expect(find.text('1 / 3'), findsOneWidget);
      expect(find.text('2 problems left today'), findsOneWidget);
      expect(find.text('Goal reached today'), findsNothing);
    });

    testWidgets('shows Goal reached today badge when target is met', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: CodeLogTheme.dark(),
          home: const Scaffold(
            body: DailyGoalCard(
              progress: DailyGoalProgress(solvedToday: 2, goal: 2),
            ),
          ),
        ),
      );

      expect(find.text('2 / 2'), findsOneWidget);
      expect(find.text('Goal reached today'), findsOneWidget);
      expect(find.text('Daily target complete'), findsOneWidget);
    });
  });
}
