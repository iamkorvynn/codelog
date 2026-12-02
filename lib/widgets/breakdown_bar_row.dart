import 'package:material_ui/material_ui.dart';

import '../theme/codelog_colors.dart';
import '../theme/codelog_text_styles.dart';
import '../utils/label_formatter.dart';

/// Horizontal breakdown bar row used in Stats and Topic cards.
class BreakdownBarRow extends StatelessWidget {
  const BreakdownBarRow({
    super.key,
    required this.label,
    required this.count,
    required this.total,
    this.color = CodeLogColors.accent,
    this.trailingText,
  });

  final String label;
  final int count;
  final int total;
  final Color color;
  final String? trailingText;

  @override
  Widget build(BuildContext context) {
    final ratio = total <= 0 ? 0.0 : (count / total).clamp(0.0, 1.0);
    final trailing = trailingText ??
        '$count (${LabelFormatter.percentage(count, total)})';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: CodeLogColors.textPrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              trailing,
              style: CodeLogTextStyles.monoBadge.copyWith(
                color: CodeLogColors.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: 7,
            backgroundColor: CodeLogColors.surfaceElevated,
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}
