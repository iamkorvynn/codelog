import 'package:codelog/theme/codelog_colors.dart';
import 'package:codelog/theme/codelog_text_styles.dart';
import 'package:codelog/theme/codelog_theme.dart';
import 'package:codelog/theme/semantic_colors.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('CodeLogTheme', () {
    test('creates Material 3 dark theme with editor surfaces', () {
      final theme = CodeLogTheme.dark();

      expect(theme.useMaterial3, isTrue);
      expect(theme.brightness, Brightness.dark);
      expect(theme.scaffoldBackgroundColor, CodeLogColors.background);
      expect(theme.colorScheme.primary, CodeLogColors.accent);
      expect(theme.colorScheme.surface, CodeLogColors.surface);
      expect(theme.cardTheme.color, CodeLogColors.surface);
    });

    test('configures input borders and navigation bar colors', () {
      final theme = CodeLogTheme.dark();

      expect(theme.inputDecorationTheme.filled, isTrue);
      expect(
        theme.inputDecorationTheme.fillColor,
        CodeLogColors.surfaceElevated,
      );
      expect(theme.navigationBarTheme.backgroundColor, CodeLogColors.surface);
    });
  });

  group('SemanticColors', () {
    test('resolves difficulty colors case-insensitively', () {
      expect(SemanticColors.forDifficultyName('Easy'), CodeLogColors.easy);
      expect(SemanticColors.forDifficultyName('medium'), CodeLogColors.medium);
      expect(SemanticColors.forDifficultyName(' HARD '), CodeLogColors.hard);
      expect(
        SemanticColors.forDifficultyName('unknown'),
        CodeLogColors.textSecondary,
      );
    });

    test('resolves built-in platform colors and fallback accent', () {
      expect(
        SemanticColors.forPlatformName('LeetCode'),
        const Color(0xFFFFA116),
      );
      expect(
        SemanticColors.forPlatformName('Codeforces'),
        const Color(0xFF60A5FA),
      );
      expect(
        SemanticColors.forPlatformName('HackerRank'),
        const Color(0xFF2EC866),
      );
      expect(
        SemanticColors.forPlatformName('CodeChef'),
        const Color(0xFFD97706),
      );
      expect(
        SemanticColors.forPlatformName('GeeksforGeeks'),
        const Color(0xFF2F8D46),
      );
      expect(
        SemanticColors.forPlatformName('AtCoder'),
        CodeLogColors.accent,
      );
    });

    test('subtleTint applies requested alpha channel', () {
      final tinted = SemanticColors.subtleTint(CodeLogColors.accent, alpha: 0.25);
      expect(tinted.a, closeTo(0.25, 0.02));
    });
  });

  group('CodeLogTextStyles', () {
    test('uses monospace font family for numeric metrics and badges', () {
      expect(CodeLogTextStyles.monoMetric.fontFamily, 'monospace');
      expect(CodeLogTextStyles.monoMetricLarge.fontFamily, 'monospace');
      expect(CodeLogTextStyles.monoBadge.fontFamily, 'monospace');
    });
  });
}
