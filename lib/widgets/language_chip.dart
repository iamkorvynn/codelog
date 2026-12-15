import 'package:material_ui/material_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../theme/codelog_colors.dart';
import '../theme/codelog_text_styles.dart';

/// Code-tag styled badge for programming language used.
class LanguageChip extends StatelessWidget {
  const LanguageChip({
    super.key,
    required this.language,
  });

  final String language;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: CodeLogColors.surfaceElevated,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: CodeLogColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(
            PhosphorIconsRegular.code,
            size: 13,
            color: CodeLogColors.textSecondary,
          ),
          const SizedBox(width: 4),
          Text(
            language,
            style: CodeLogTextStyles.monoBadge.copyWith(
              color: CodeLogColors.textPrimary,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}
