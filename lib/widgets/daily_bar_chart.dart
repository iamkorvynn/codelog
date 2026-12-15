import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/stats_summary.dart';
import '../theme/codelog_colors.dart';
import '../theme/codelog_motion.dart';
import '../theme/codelog_text_styles.dart';
import '../utils/date_formatters.dart';
import '../utils/label_formatter.dart';

/// Bar chart showing daily solved counts for 7-day or 30-day windows with grow-in motion.
class DailyBarChart extends StatelessWidget {
  const DailyBarChart({
    super.key,
    required this.series,
    this.height = 136,
  });

  final List<DailyCount> series;
  final double height;

  @override
  Widget build(BuildContext context) {
    if (series.isEmpty) {
      return const SizedBox.shrink();
    }

    final maxCount = series.fold<int>(
      1,
      (maxVal, item) => math.max(maxVal, item.count),
    );
    final isCompact = series.length > 10;
    final seriesKey = ValueKey<String>(
      '${series.length}_${series.first.day.millisecondsSinceEpoch}_$maxCount',
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        SizedBox(
          height: height,
          child: TweenAnimationBuilder<double>(
            key: seriesKey,
            tween: Tween<double>(begin: 0.0, end: 1.0),
            duration: CodeLogMotion.duration(context, CodeLogMotion.chart),
            curve: CodeLogMotion.standardCurve,
            builder: (context, animValue, _) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: List<Widget>.generate(series.length, (index) {
                  final item = series[index];
                  final ratio = item.count / maxCount;
                  final tooltip =
                      '${DateFormatters.formatCompactDate(item.day)}: '
                      '${LabelFormatter.countNoun(item.count, 'problem')}';

                  // Subtle left-to-right stagger across bars inside the single tween.
                  final staggerStart =
                      (index / math.max(1, series.length)) * 0.35;
                  final barProgress =
                      ((animValue - staggerStart) / (1.0 - staggerStart))
                          .clamp(0.0, 1.0);
                  final targetFactor = item.count == 0
                      ? 0.05
                      : ratio.clamp(0.14, 1.0);

                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: isCompact ? 1 : 4,
                      ),
                      child: Tooltip(
                        message: tooltip,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: <Widget>[
                            if (!isCompact)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 4),
                                child: Text(
                                  '${item.count}',
                                  style: CodeLogTextStyles.monoBadge.copyWith(
                                    fontSize: 10,
                                    color: item.count > 0
                                        ? CodeLogColors.textSecondary
                                        : CodeLogColors.textMuted,
                                  ),
                                ),
                              ),
                            Flexible(
                              child: FractionallySizedBox(
                                heightFactor: targetFactor,
                                alignment: Alignment.bottomCenter,
                                child: Transform.scale(
                                  scaleY: barProgress.clamp(0.05, 1.0),
                                  alignment: Alignment.bottomCenter,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: item.count == 0
                                          ? CodeLogColors.surfaceElevated
                                          : CodeLogColors.accent,
                                      borderRadius: BorderRadius.vertical(
                                        top: Radius.circular(isCompact ? 2 : 5),
                                        bottom:
                                            Radius.circular(isCompact ? 1 : 2),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        if (!isCompact)
          Row(
            children: series.map((item) {
              return Expanded(
                child: Text(
                  DateFormatters.formatWeekdayShort(item.day),
                  textAlign: TextAlign.center,
                  style: CodeLogTextStyles.mutedCaption.copyWith(fontSize: 10),
                ),
              );
            }).toList(),
          )
        else
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text(
                DateFormatters.formatCompactDate(series.first.day),
                style: CodeLogTextStyles.mutedCaption.copyWith(fontSize: 11),
              ),
              Text(
                DateFormatters.formatCompactDate(
                  series[series.length ~/ 2].day,
                ),
                style: CodeLogTextStyles.mutedCaption.copyWith(fontSize: 11),
              ),
              Text(
                DateFormatters.formatCompactDate(series.last.day),
                style: CodeLogTextStyles.mutedCaption.copyWith(fontSize: 11),
              ),
            ],
          ),
      ],
    );
  }
}
