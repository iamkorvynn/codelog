import 'package:material_ui/material_ui.dart';

import '../theme/codelog_colors.dart';
import '../theme/codelog_motion.dart';
import '../theme/codelog_text_styles.dart';

/// Compact KPI tile displaying a monospace value, label, and optional subtext.
class StatKpiCard extends StatelessWidget {
  const StatKpiCard({
    super.key,
    required this.label,
    required this.value,
    this.icon,
    this.accentColor = CodeLogColors.accent,
    this.subtitle,
  });

  final String label;
  final String value;
  final IconData? icon;
  final Color accentColor;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: CodeLogTextStyles.mutedCaption,
                  ),
                ),
                if (icon != null)
                  Icon(icon, size: 16, color: accentColor),
              ],
            ),
            const SizedBox(height: 8),
            AnimatedSwitcher(
              duration: CodeLogMotion.duration(context, CodeLogMotion.micro),
              switchInCurve: CodeLogMotion.standardCurve,
              transitionBuilder: (child, anim) => FadeTransition(
                opacity: anim,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, 0.12),
                    end: Offset.zero,
                  ).animate(anim),
                  child: child,
                ),
              ),
              child: Align(
                key: ValueKey<String>(value),
                alignment: Alignment.centerLeft,
                child: Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: CodeLogTextStyles.monoMetric.copyWith(
                    color: CodeLogColors.textPrimary,
                  ),
                ),
              ),
            ),
            if (subtitle != null) ...<Widget>[
              const SizedBox(height: 4),
              Text(
                subtitle!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: CodeLogTextStyles.mutedCaption.copyWith(fontSize: 11),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
