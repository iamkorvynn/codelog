import 'package:material_ui/material_ui.dart';

/// Shared motion timings, spring curves, reduced-motion checks, and route builders.
abstract final class CodeLogMotion {
  /// Allows widget tests to disable infinite loops explicitly if needed.
  static bool allowLoopingAnimations = true;

  static const Duration micro = Duration(milliseconds: 180);
  static const Duration transition = Duration(milliseconds: 320);
  static const Duration chart = Duration(milliseconds: 420);
  static const Duration staggerStep = Duration(milliseconds: 50);
  static const Duration maxStaggerDelay = Duration(milliseconds: 350);

  static const Curve standardCurve = Curves.easeOutCubic;
  static const Curve springCurve = Curves.easeOutBack;

  static const SpringDescription sheetSpring = SpringDescription(
    mass: 1.0,
    stiffness: 260.0,
    damping: 22.0,
  );

  /// Returns true when the platform requests reduced motion.
  static bool isReduced(BuildContext context) {
    return MediaQuery.maybeDisableAnimationsOf(context) ?? false;
  }

  /// Returns [normal] when motion is enabled, or [Duration.zero] under reduced motion.
  static Duration duration(BuildContext context, Duration normal) {
    return isReduced(context) ? Duration.zero : normal;
  }

  /// Returns true when ambient looping animations (such as skeleton shimmer) may run.
  /// Disabled under reduced motion or inside automated test bindings so `pumpAndSettle`
  /// never hangs.
  static bool shouldLoop(BuildContext context) {
    if (!allowLoopingAnimations || isReduced(context)) {
      return false;
    }
    final bindingName = WidgetsBinding.instance.runtimeType.toString();
    return !bindingName.contains('Test');
  }

  /// Computes a bounded stagger delay for list/card entrance index [index].
  static Duration delayForIndex(BuildContext context, int index) {
    if (isReduced(context) || index <= 0) {
      return Duration.zero;
    }
    final ms = (index * staggerStep.inMilliseconds)
        .clamp(0, maxStaggerDelay.inMilliseconds);
    return Duration(milliseconds: ms);
  }

  /// AnimationStyle applied to modal bottom sheets for crisp spring-like motion.
  static AnimationStyle sheetAnimationStyle(BuildContext context) {
    return AnimationStyle(
      duration: duration(context, const Duration(milliseconds: 360)),
      reverseDuration: duration(context, const Duration(milliseconds: 240)),
      curve: springCurve,
      reverseCurve: Curves.easeInCubic,
    );
  }

  /// Builds a smooth fade-through + subtle vertical slide route transition.
  static Route<T> route<T>(Widget page) {
    return PageRouteBuilder<T>(
      transitionDuration: transition,
      reverseTransitionDuration: const Duration(milliseconds: 240),
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        if (isReduced(context)) {
          return child;
        }
        final curved = CurvedAnimation(
          parent: animation,
          curve: standardCurve,
          reverseCurve: Curves.easeInCubic,
        );
        final offsetAnimation = Tween<Offset>(
          begin: const Offset(0, 0.04),
          end: Offset.zero,
        ).animate(curved);

        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: offsetAnimation,
            child: child,
          ),
        );
      },
    );
  }
}
