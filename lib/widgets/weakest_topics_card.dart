import 'package:material_ui/material_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../models/topic_summary.dart';
import '../theme/codelog_colors.dart';
import '../theme/codelog_text_styles.dart';
import '../theme/semantic_colors.dart';
import '../utils/label_formatter.dart';

/// Highlights the weakest topics (fewest solved / lowest share) to practise next.
class WeakestTopicsCard extends StatelessWidget {
  const WeakestTopicsCard({
    super.key,
    required this.weakestTopics,
    required this.hasAnyProblems,
    this.onSelectTopic,
  });

  final List<TopicSummary> weakestTopics;
  final bool hasAnyProblems;
  final ValueChanged<TopicSummary>? onSelectTopic;

  @override
  Widget build(BuildContext context) {
    if (weakestTopics.isEmpty) {
      return const SizedBox.shrink();
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(
                  PhosphorIconsRegular.lightbulb,
                  size: 18,
                  color: CodeLogColors.medium,
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Weakest Topics — Practise Next',
                    style: CodeLogTextStyles.sectionTitle,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              hasAnyProblems
                  ? 'Lowest solved count & share across your topics'
                  : 'Start logging problems to track topic gaps',
              style: CodeLogTextStyles.mutedCaption,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: weakestTopics.map((topic) {
                final pct = '${(topic.shareOfTotal * 100).round()}%';
                return ActionChip(
                  onPressed: onSelectTopic == null
                      ? null
                      : () => onSelectTopic!(topic),
                  avatar: Icon(
                    PhosphorIconsFill.lightning,
                    size: 15,
                    color: topic.totalSolved == 0
                        ? CodeLogColors.medium
                        : CodeLogColors.accent,
                  ),
                  backgroundColor: SemanticColors.subtleTint(
                    CodeLogColors.medium,
                    alpha: 0.1,
                  ),
                  side: BorderSide(
                    color: SemanticColors.subtleTint(
                      CodeLogColors.medium,
                      alpha: 0.35,
                    ),
                  ),
                  label: Text(
                    '${topic.name} · '
                    '${LabelFormatter.countNoun(topic.totalSolved, 'solved', plural: 'solved')}'
                    ' ($pct)',
                    style: CodeLogTextStyles.monoBadge.copyWith(
                      fontSize: 11,
                      color: CodeLogColors.textPrimary,
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}
