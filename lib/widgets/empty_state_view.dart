import 'package:material_ui/material_ui.dart';

import '../theme/codelog_colors.dart';
import '../theme/codelog_motion.dart';
import 'motion_widgets.dart';

/// Animated empty-state card/view with staggered icon badge, text, and action button.
class EmptyStateView extends StatelessWidget {
  const EmptyStateView({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            StaggeredEntrance(
              index: 0,
              beginScale: 0.86,
              duration: CodeLogMotion.transition,
              child: Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: CodeLogColors.surfaceElevated,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: CodeLogColors.accent.withValues(alpha: 0.35),
                  ),
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: CodeLogColors.accent.withValues(alpha: 0.08),
                      blurRadius: 16,
                      spreadRadius: 1,
                    ),
                  ],
                ),
                child: Icon(
                  icon,
                  size: 30,
                  color: CodeLogColors.accent,
                ),
              ),
            ),
            const SizedBox(height: 16),
            StaggeredEntrance(
              index: 1,
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: CodeLogColors.textPrimary,
                    ),
              ),
            ),
            const SizedBox(height: 8),
            StaggeredEntrance(
              index: 2,
              child: Text(
                message,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: CodeLogColors.textSecondary,
                    ),
              ),
            ),
            if (actionLabel != null && onAction != null) ...<Widget>[
              const SizedBox(height: 20),
              StaggeredEntrance(
                index: 3,
                child: AnimatedPressScale(
                  child: FilledButton.icon(
                    onPressed: onAction,
                    icon: const Icon(Icons.add_rounded, size: 16),
                    label: Text(actionLabel!),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
