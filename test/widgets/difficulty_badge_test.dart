import 'package:codelog/models/difficulty.dart';
import 'package:codelog/theme/codelog_colors.dart';
import 'package:codelog/theme/codelog_theme.dart';
import 'package:codelog/widgets/difficulty_badge.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('DifficultyBadge', () {
    testWidgets('renders Easy, Medium, and Hard labels with semantic colors', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: CodeLogTheme.dark(),
          home: const Scaffold(
            body: Column(
              children: <Widget>[
                DifficultyBadge(difficulty: Difficulty.easy),
                DifficultyBadge(difficulty: Difficulty.medium),
                DifficultyBadge(difficulty: Difficulty.hard, compact: true),
              ],
            ),
          ),
        ),
      );

      final easyText = tester.widget<Text>(find.text('Easy'));
      final mediumText = tester.widget<Text>(find.text('Medium'));
      final hardText = tester.widget<Text>(find.text('Hard'));

      expect(easyText.style?.color, CodeLogColors.easy);
      expect(mediumText.style?.color, CodeLogColors.medium);
      expect(hardText.style?.color, CodeLogColors.hard);
      expect(hardText.style?.fontSize, 11);
    });
  });
}
