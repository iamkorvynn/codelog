import 'package:material_ui/material_ui.dart';

import 'codelog_colors.dart';

/// Typography helpers including monospace numeric styles for metrics and badges.
abstract final class CodeLogTextStyles {
  static const TextStyle monoMetric = TextStyle(
    fontFamily: 'monospace',
    fontWeight: FontWeight.w700,
    fontSize: 22,
    color: CodeLogColors.textPrimary,
    letterSpacing: -0.5,
  );

  static const TextStyle monoMetricLarge = TextStyle(
    fontFamily: 'monospace',
    fontWeight: FontWeight.w800,
    fontSize: 30,
    color: CodeLogColors.textPrimary,
    letterSpacing: -0.8,
  );

  static const TextStyle monoBadge = TextStyle(
    fontFamily: 'monospace',
    fontWeight: FontWeight.w600,
    fontSize: 12,
    letterSpacing: 0.2,
  );

  static const TextStyle monoTitle = TextStyle(
    fontFamily: 'monospace',
    fontWeight: FontWeight.w600,
    fontSize: 14,
    color: CodeLogColors.textPrimary,
    letterSpacing: -0.2,
  );

  static const TextStyle monoCode = TextStyle(
    fontFamily: 'monospace',
    fontWeight: FontWeight.w400,
    fontSize: 13,
    color: CodeLogColors.textPrimary,
    height: 1.5,
  );

  static const TextStyle sectionTitle = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    color: CodeLogColors.textPrimary,
    letterSpacing: 0.1,
  );

  static const TextStyle mutedCaption = TextStyle(
    fontSize: 12,
    color: CodeLogColors.textSecondary,
  );
}
