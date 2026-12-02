import 'package:codelog/theme/codelog_theme.dart';
import 'package:codelog/widgets/confirm_dialog.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('ConfirmDialog', () {
    testWidgets('returns true on confirm and false on cancel', (tester) async {
      bool? lastResult;

      await tester.pumpWidget(
        MaterialApp(
          theme: CodeLogTheme.dark(),
          home: Builder(
            builder: (context) => Scaffold(
              body: ElevatedButton(
                onPressed: () async {
                  lastResult = await ConfirmDialog.show(
                    context,
                    title: 'Delete Problem',
                    message: 'Are you sure?',
                    confirmLabel: 'Delete',
                  );
                },
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Delete Problem'), findsOneWidget);

      await tester.tap(find.text('Cancel'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(lastResult, isFalse);

      await tester.tap(find.text('Open'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      await tester.tap(find.text('Delete'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(lastResult, isTrue);
    });
  });
}
