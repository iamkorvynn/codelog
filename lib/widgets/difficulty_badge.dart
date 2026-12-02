import 'package:material_ui/material_ui.dart';

import '../models/difficulty.dart';
import '../theme/codelog_text_styles.dart';
import '../theme/semantic_colors.dart';

/// Compact semantic badge showing problem difficulty (Easy / Medium / Hard).
class DifficultyBadge extends StatelessWidget {
  const DifficultyBadge({
    super.key,
    required this.difficulty,
    this.compact = false,
  });

  final Difficulty difficulty;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final color = SemanticColors.forDifficultyName(difficulty.label);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 7 : 9,
        vertical: compact ? 2 : 4,
      ),
      decoration: BoxDecoration(
        color: SemanticColors.subtleTint(color, alpha: 0.16),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: SemanticColors.subtleTint(color, alpha: 0.45),
        ),
      ),
      child: Text(
        difficulty.label,
        style: CodeLogTextStyles.monoBadge.copyWith(
          color: color,
          fontSize: compact ? 11 : 12,
        ),
      ),
    );
  }
}
