import 'package:material_ui/material_ui.dart';

import '../models/streak_summary.dart';
import '../theme/codelog_colors.dart';
import '../theme/codelog_motion.dart';
import '../theme/codelog_text_styles.dart';
import '../utils/date_formatters.dart';
import '../utils/label_formatter.dart';

/// Small 4-week calendar grid showing practised vs missed days.
class StreakCalendarGrid extends StatelessWidget {
  const StreakCalendarGrid({
    super.key,
    required this.days,
  });

  final List<DayPractice> days;

  @override
  Widget build(BuildContext context) {
    if (days.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (days.length >= 7) ...<Widget>[
          Row(
            children: List<Widget>.generate(7, (col) {
              final label = DateFormatters.formatWeekdayShort(days[col].day)
                  .substring(0, 1);
              return Expanded(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: CodeLogTextStyles.mutedCaption.copyWith(
                    fontSize: 10,
                    color: CodeLogColors.textMuted,
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 6),
        ],
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: days.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            crossAxisSpacing: 6,
            mainAxisSpacing: 6,
            childAspectRatio: 1.15,
          ),
          itemBuilder: (context, index) {
            final item = days[index];
            final color = _cellColor(item.problemCount);
            final label =
                '${DateFormatters.formatCompactDate(item.day)}: '
                '${LabelFormatter.countNoun(item.problemCount, 'problem')}';

            return Tooltip(
              message: label,
              child: AnimatedContainer(
                duration: CodeLogMotion.duration(context, CodeLogMotion.micro),
                curve: CodeLogMotion.standardCurve,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: item.isToday
                        ? CodeLogColors.textPrimary
                        : CodeLogColors.border,
                    width: item.isToday ? 1.5 : 1,
                  ),
                ),
                child: Text(
                  '${item.day.day}',
                  style: CodeLogTextStyles.monoBadge.copyWith(
                    fontSize: 10,
                    color: item.practised
                        ? CodeLogColors.onAccent
                        : CodeLogColors.textMuted,
                  ),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: Wrap(
            alignment: WrapAlignment.end,
            spacing: 12,
            runSpacing: 6,
            children: <Widget>[
              _LegendDot(color: CodeLogColors.streakEmpty, label: 'Missed'),
              _LegendDot(
                color: CodeLogColors.accent.withValues(alpha: 0.7),
                label: '1 solved',
              ),
              const _LegendDot(
                color: CodeLogColors.accent,
                label: '2+ solved',
              ),
            ],
          ),
        ),
      ],
    );
  }

  Color _cellColor(int count) {
    if (count <= 0) return CodeLogColors.streakEmpty;
    if (count == 1) return CodeLogColors.accent.withValues(alpha: 0.72);
    return CodeLogColors.accent;
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
            border: Border.all(color: CodeLogColors.border),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: CodeLogTextStyles.mutedCaption.copyWith(fontSize: 11),
        ),
      ],
    );
  }
}
