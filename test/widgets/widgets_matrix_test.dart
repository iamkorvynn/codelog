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
}
