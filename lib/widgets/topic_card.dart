import 'package:material_ui/material_ui.dart';

import '../models/topic_summary.dart';
import '../theme/codelog_colors.dart';
import '../theme/codelog_motion.dart';
import '../theme/codelog_text_styles.dart';
import '../theme/semantic_colors.dart';
import '../utils/duration_formatter.dart';
import '../utils/label_formatter.dart';
import 'motion_widgets.dart';

/// Card displaying a topic's solved count, difficulty breakdown, and total time.
class TopicCard extends StatelessWidget {
  const TopicCard({
    super.key,
    required this.summary,
    this.isWeakestHighlight = false,
    this.onTap,
    this.onPractice,
    this.onDelete,
  });

  final TopicSummary summary;
  final bool isWeakestHighlight;
  final VoidCallback? onTap;
  final VoidCallback? onPractice;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    return AnimatedPressScale(
      enabled: onTap != null,
      child: Card(
        clipBehavior: Clip.antiAlias,
        color: isWeakestHighlight
            ? CodeLogColors.accent.withValues(alpha: 0.05)
            : CodeLogColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: isWeakestHighlight
                ? CodeLogColors.accent.withValues(alpha: 0.45)
                : CodeLogColors.border,
          ),
        ),
        child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: <Widget>[
                        Text(
                          summary.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: CodeLogColors.textPrimary,
                          ),
                        ),
                        if (isWeakestHighlight)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: SemanticColors.subtleTint(
                                CodeLogColors.accent,
                                alpha: 0.14,
                              ),
                              borderRadius: BorderRadius.circular(5),
                              border: Border.all(
                                color: SemanticColors.subtleTint(
                                  CodeLogColors.accent,
                                  alpha: 0.35,
                                ),
                              ),
                            ),
                            child: Text(
                              'Practice next',
                              style: CodeLogTextStyles.monoBadge.copyWith(
                                fontSize: 10,
                                color: CodeLogColors.accent,
                              ),
                            ),
                          ),
                        if (summary.isCustom)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: CodeLogColors.surfaceElevated,
                              borderRadius: BorderRadius.circular(5),
                              border: Border.all(color: CodeLogColors.border),
                            ),
                            child: Text(
                              'Custom',
                              style: CodeLogTextStyles.monoBadge.copyWith(
                                fontSize: 10,
                                color: CodeLogColors.accent,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        LabelFormatter.countNoun(summary.totalSolved, 'solved',
                            plural: 'solved'),
                        style: CodeLogTextStyles.monoBadge.copyWith(
                          fontSize: 11,
                          color: summary.totalSolved > 0
                              ? CodeLogColors.textPrimary
                              : CodeLogColors.textMuted,
                        ),
                      ),
                      Text(
                        ' · ',
                        style: CodeLogTextStyles.monoBadge.copyWith(
                          fontSize: 11,
                          color: CodeLogColors.textMuted,
                        ),
                      ),
                      Text(
                        DurationFormatter.formatMinutes(summary.totalMinutes),
                        style: CodeLogTextStyles.monoBadge.copyWith(
                          fontSize: 11,
                          color: CodeLogColors.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 10),
              _DifficultySegmentedBar(summary: summary),
              const SizedBox(height: 10),
              Row(
                children: <Widget>[
                  _MiniDiffPill(
                    label: 'E',
                    count: summary.easyCount,
                    color: CodeLogColors.easy,
                  ),
                  const SizedBox(width: 6),
                  _MiniDiffPill(
                    label: 'M',
                    count: summary.mediumCount,
                    color: CodeLogColors.medium,
                  ),
                  const SizedBox(width: 6),
                  _MiniDiffPill(
                    label: 'H',
                    count: summary.hardCount,
                    color: CodeLogColors.hard,
                  ),
                  const Spacer(),
                  if (onDelete != null && summary.isCustom) ...<Widget>[
                    IconButton(
                      onPressed: onDelete,
                      tooltip: 'Delete custom topic ${summary.name}',
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        size: 18,
                        color: CodeLogColors.textSecondary,
                      ),
                      visualDensity: VisualDensity.compact,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                  if (onPractice != null) ...<Widget>[
                    const SizedBox(width: 8),
                    IconButton(
                      onPressed: onPractice,
                      tooltip: 'Log problem in ${summary.name}',
                      icon: const Icon(
                        Icons.add_circle_outline_rounded,
                        size: 18,
                        color: CodeLogColors.accent,
                      ),
                      visualDensity: VisualDensity.compact,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    ),
    );
  }
}

class _DifficultySegmentedBar extends StatelessWidget {
  const _DifficultySegmentedBar({required this.summary});

  final TopicSummary summary;

  @override
  Widget build(BuildContext context) {
    if (summary.totalSolved == 0) {
      return Container(
        height: 6,
        decoration: BoxDecoration(
          color: CodeLogColors.surfaceElevated,
          borderRadius: BorderRadius.circular(999),
        ),
      );
    }

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.0, end: 1.0),
      duration: CodeLogMotion.duration(context, CodeLogMotion.chart),
      curve: CodeLogMotion.standardCurve,
      builder: (context, progress, child) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: Transform.scale(
            scaleX: progress,
            alignment: Alignment.centerLeft,
            child: child,
          ),
        );
      },
      child: SizedBox(
        height: 6,
        child: Row(
          children: <Widget>[
            if (summary.easyCount > 0)
              Expanded(
                flex: summary.easyCount,
                child: Container(color: CodeLogColors.easy),
              ),
            if (summary.mediumCount > 0)
              Expanded(
                flex: summary.mediumCount,
                child: Container(color: CodeLogColors.medium),
              ),
            if (summary.hardCount > 0)
              Expanded(
                flex: summary.hardCount,
                child: Container(color: CodeLogColors.hard),
              ),
          ],
        ),
      ),
    );
  }
}

class _MiniDiffPill extends StatelessWidget {
  const _MiniDiffPill({
    required this.label,
    required this.count,
    required this.color,
  });

  final String label;
  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: SemanticColors.subtleTint(color, alpha: 0.12),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Text(
        '$label:$count',
        style: CodeLogTextStyles.monoBadge.copyWith(
          fontSize: 11,
          color: count > 0 ? color : CodeLogColors.textMuted,
        ),
      ),
    );
  }
}
