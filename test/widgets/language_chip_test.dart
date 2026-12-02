import 'package:codelog/theme/codelog_theme.dart';
import 'package:codelog/widgets/language_chip.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('LanguageChip', () {
    testWidgets('displays language label and code icon', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: CodeLogTheme.dark(),
          home: const Scaffold(
            body: LanguageChip(language: 'Rust'),
          ),
        ),
      );

      expect(find.text('Rust'), findsOneWidget);
      expect(find.byIcon(Icons.code_rounded), findsOneWidget);
    });
  });
}
