import 'package:codelog/constants/languages.dart';
import 'package:codelog/constants/platforms.dart';
import 'package:codelog/constants/topics.dart';
import 'package:codelog/theme/codelog_colors.dart';
import 'package:codelog/theme/codelog_text_styles.dart';
import 'package:codelog/theme/codelog_theme.dart';
import 'package:codelog/theme/semantic_colors.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('Theme & Palette edge cases', () {
    test('dark theme uses dark color scheme and outline borders', () {
      final theme = CodeLogTheme.dark();
      expect(theme.colorScheme.brightness, Brightness.dark);
      expect(theme.colorScheme.outline, CodeLogColors.border);
      expect(theme.colorScheme.error, CodeLogColors.danger);
      expect(theme.dividerTheme.color, CodeLogColors.border);
    });

    test('floating action button uses accent and dark onAccent colors', () {
      final theme = CodeLogTheme.dark();
      expect(theme.floatingActionButtonTheme.backgroundColor, CodeLogColors.accent);
      expect(theme.floatingActionButtonTheme.foregroundColor, CodeLogColors.onAccent);
    });

    test('SemanticColors resolves mixed-case platform names', () {
      expect(
        SemanticColors.forPlatformName('LEETCODE'),
        const Color(0xFFFFA116),
      );
      expect(
        SemanticColors.forPlatformName('  codeforces  '),
        const Color(0xFF60A5FA),
      );
      expect(
        SemanticColors.forPlatformName('hackerrank'),
        const Color(0xFF2EC866),
      );
      expect(
        SemanticColors.forPlatformName('CODECHEF'),
        const Color(0xFFD97706),
      );
      expect(
        SemanticColors.forPlatformName('geeksforgeeks'),
        const Color(0xFF2F8D46),
      );
    });

    test('SemanticColors falls back to accent for unknown platforms', () {
      expect(SemanticColors.forPlatformName('SPOJ'), CodeLogColors.accent);
      expect(SemanticColors.forPlatformName(''), CodeLogColors.accent);
    });

    test('CodeLogTextStyles defines distinct sizes for metrics and captions', () {
      expect(CodeLogTextStyles.monoMetricLarge.fontSize, 30);
      expect(CodeLogTextStyles.monoMetric.fontSize, 22);
      expect(CodeLogTextStyles.monoBadge.fontSize, 12);
      expect(CodeLogTextStyles.sectionTitle.fontWeight, FontWeight.w600);
      expect(CodeLogTextStyles.mutedCaption.color, CodeLogColors.textSecondary);
    });
  });

  group('Constants canonicalization edge cases', () {
    for (final topic in BuiltInTopics.all) {
      test('BuiltInTopics canonicalizes lowercase "$topic"', () {
        expect(BuiltInTopics.canonicalize('  ${topic.toLowerCase()}  '), topic);
        expect(BuiltInTopics.isBuiltIn(topic.toUpperCase()), isTrue);
      });
    }

    for (final platform in BuiltInPlatforms.presets) {
      test('BuiltInPlatforms canonicalizes uppercase "$platform"', () {
        expect(
          BuiltInPlatforms.canonicalize(' ${platform.toUpperCase()} '),
          platform,
        );
        expect(BuiltInPlatforms.isBuiltIn(platform.toLowerCase()), isTrue);
      });
    }

    for (final lang in CommonLanguages.presets) {
      test('CommonLanguages canonicalizes lowercase "$lang"', () {
        expect(
          CommonLanguages.canonicalize(' ${lang.toLowerCase()} '),
          lang,
        );
      });
    }
  });
}
