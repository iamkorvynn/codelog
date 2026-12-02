import 'package:codelog/models/stats_summary.dart';
import 'package:codelog/theme/codelog_theme.dart';
import 'package:codelog/widgets/daily_bar_chart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('DailyBarChart', () {
    testWidgets('renders 7-day series with weekday labels and counts', (
      tester,
    ) async {
      final series = List<DailyCount>.generate(
        7,
        (i) => DailyCount(
          day: DateTime(2026, 11, 26 + i),
          count: i == 6 ? 4 : 0,
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: CodeLogTheme.dark(),
          home: Scaffold(
            body: DailyBarChart(series: series),
          ),
        ),
      );

      expect(find.text('4'), findsOneWidget);
      expect(find.text('Wed'), findsOneWidget);
      expect(find.text('Thu'), findsOneWidget);
    });

    testWidgets('renders 30-day compact series with range axis labels', (
      tester,
    ) async {
      final series = List<DailyCount>.generate(
        30,
        (i) => DailyCount(
          day: DateTime(2026, 11, 3 + i),
          count: i % 3,
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: CodeLogTheme.dark(),
          home: Scaffold(
            body: DailyBarChart(series: series),
          ),
        ),
      );

      expect(find.text('Nov 3'), findsOneWidget);
      expect(find.text('Dec 2'), findsOneWidget);
    });
  });
}
