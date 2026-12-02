import 'package:codelog/models/models.dart';
import 'package:codelog/theme/codelog_theme.dart';
import 'package:codelog/widgets/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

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
      await tester.tap(find.byIcon(Icons.tune_rounded));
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
}
