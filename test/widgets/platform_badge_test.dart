import 'package:codelog/theme/codelog_colors.dart';
import 'package:codelog/theme/codelog_theme.dart';
import 'package:codelog/widgets/platform_badge.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('PlatformBadge', () {
    testWidgets('renders preset and custom platform names cleanly', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: CodeLogTheme.dark(),
          home: const Scaffold(
            body: Column(
              children: <Widget>[
                PlatformBadge(platform: 'LeetCode'),
                PlatformBadge(platform: 'AtCoder', compact: true),
              ],
            ),
          ),
        ),
      );

      final lc = tester.widget<Text>(find.text('LeetCode'));
      final custom = tester.widget<Text>(find.text('AtCoder'));

      expect(lc.style?.color, const Color(0xFFFFA116));
      expect(custom.style?.color, CodeLogColors.accent);
      expect(custom.style?.fontSize, 11);
    });
  });
}
