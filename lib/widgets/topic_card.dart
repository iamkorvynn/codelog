import 'package:material_ui/material_ui.dart';

import '../models/topic_summary.dart';
import '../theme/codelog_colors.dart';
import '../theme/codelog_text_styles.dart';
import '../theme/semantic_colors.dart';
import '../utils/duration_formatter.dart';
import '../utils/label_formatter.dart';

/// Card displaying a topic's solved count, difficulty breakdown, and total time.
class TopicCard extends StatelessWidget {
  const TopicCard({
    super.key,
    required this.summary,
    this.onTap,
    this.onPractice,
    this.onDelete,
  });

  final TopicSummary summary;
  final VoidCallback? onTap;
  final VoidCallback? onPractice;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Row(
                      children: <Widget>[
                        Flexible(
                          child: Text(
                            summary.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: CodeLogColors.textPrimary,
                            ),
                          ),
                        ),
                        if (summary.isCustom) ...<Widget>[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: SemanticColors.subtleTint(
                                CodeLogColors.accent,
                              ),
                              borderRadius: BorderRadius.circular(5),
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
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    LabelFormatter.countNoun(summary.totalSolved, 'solved',
                        plural: 'solved'),
                    style: CodeLogTextStyles.monoBadge.copyWith(
                      color: summary.totalSolved > 0
                          ? CodeLogColors.accent
                          : CodeLogColors.textMuted,
                    ),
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
                  const Icon(
                    Icons.timer_outlined,
                    size: 13,
                    color: CodeLogColors.textSecondary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    DurationFormatter.formatMinutes(summary.totalMinutes),
                    style: CodeLogTextStyles.monoBadge.copyWith(
                      fontSize: 11,
                      color: CodeLogColors.textSecondary,
                    ),
                  ),
                  if (onDelete != null && summary.isCustom) ...<Widget>[
                    const SizedBox(width: 8),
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

    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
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
