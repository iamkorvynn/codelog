import 'package:material_ui/material_ui.dart';

import '../theme/codelog_text_styles.dart';
import '../theme/semantic_colors.dart';

/// Compact badge displaying the coding platform name with a subtle tint.
class PlatformBadge extends StatelessWidget {
  const PlatformBadge({
    super.key,
    required this.platform,
    this.compact = false,
  });

  final String platform;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final color = SemanticColors.forPlatformName(platform);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 7 : 9,
        vertical: compact ? 2 : 4,
      ),
      decoration: BoxDecoration(
        color: SemanticColors.subtleTint(color, alpha: 0.14),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: SemanticColors.subtleTint(color, alpha: 0.38),
        ),
      ),
      child: Text(
        platform,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: CodeLogTextStyles.monoBadge.copyWith(
          color: color,
          fontSize: compact ? 11 : 12,
        ),
      ),
    );
  }
}
