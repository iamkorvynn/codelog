import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/codelog_colors.dart';
import '../theme/codelog_motion.dart';

/// Staggers a card or list row in with a smooth fade, rise, and subtle scale.
/// Uses a Ticker-driven AnimationController (no Timers) and respects reduced motion.
class StaggeredEntrance extends StatefulWidget {
  const StaggeredEntrance({
    super.key,
    required this.child,
    this.index = 0,
    this.duration = CodeLogMotion.transition,
    this.slideOffset = const Offset(0, 0.035),
    this.beginScale = 0.985,
  });

  final Widget child;
  final int index;
  final Duration duration;
  final Offset slideOffset;
  final double beginScale;

  @override
  State<StaggeredEntrance> createState() => _StaggeredEntranceState();
}

class _StaggeredEntranceState extends State<StaggeredEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;

    if (CodeLogMotion.isReduced(context)) {
      _controller.value = 1.0;
      return;
    }

    final delay = CodeLogMotion.delayForIndex(context, widget.index);
    final total = delay + widget.duration;
    _controller.duration = total;
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (CodeLogMotion.isReduced(context)) {
      return widget.child;
    }

    final delay = CodeLogMotion.delayForIndex(context, widget.index);
    final totalMs = (delay + widget.duration).inMilliseconds;
    final startInterval =
        totalMs <= 0 ? 0.0 : (delay.inMilliseconds / totalMs).clamp(0.0, 0.85);

    final curved = CurvedAnimation(
      parent: _controller,
      curve: Interval(startInterval, 1.0, curve: CodeLogMotion.standardCurve),
    );

    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: widget.slideOffset,
          end: Offset.zero,
        ).animate(curved),
        child: ScaleTransition(
          scale: Tween<double>(
            begin: widget.beginScale,
            end: 1.0,
          ).animate(curved),
          child: widget.child,
        ),
      ),
    );
  }
}

/// Tactile press-scale micro-interaction that does not compete in the gesture arena.
class AnimatedPressScale extends StatefulWidget {
  const AnimatedPressScale({
    super.key,
    required this.child,
    this.pressedScale = 0.975,
    this.enabled = true,
  });

  final Widget child;
  final double pressedScale;
  final bool enabled;

  @override
  State<AnimatedPressScale> createState() => _AnimatedPressScaleState();
}

class _AnimatedPressScaleState extends State<AnimatedPressScale> {
  bool _pressed = false;

  void _setPressed(bool next) {
    if (!widget.enabled || _pressed == next) return;
    setState(() => _pressed = next);
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled || CodeLogMotion.isReduced(context)) {
      return widget.child;
    }
    return Listener(
      onPointerDown: (_) => _setPressed(true),
      onPointerUp: (_) => _setPressed(false),
      onPointerCancel: (_) => _setPressed(false),
      child: AnimatedScale(
        scale: _pressed ? widget.pressedScale : 1.0,
        duration: CodeLogMotion.duration(context, CodeLogMotion.micro),
        curve: CodeLogMotion.springCurve,
        child: widget.child,
      ),
    );
  }
}

/// Triggers a crisp damped horizontal shake whenever [shakeKey] increments.
class ErrorShake extends StatefulWidget {
  const ErrorShake({
    super.key,
    required this.shakeKey,
    required this.child,
  });

  final int shakeKey;
  final Widget child;

  @override
  State<ErrorShake> createState() => _ErrorShakeState();
}

class _ErrorShakeState extends State<ErrorShake>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 340),
    );
  }

  @override
  void didUpdateWidget(ErrorShake oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.shakeKey != oldWidget.shakeKey &&
        !CodeLogMotion.isReduced(context)) {
      _controller.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = _controller.value;
        final dx = t == 0 || t == 1
            ? 0.0
            : math.sin(t * math.pi * 4) * 7.0 * (1.0 - t);
        return Transform.translate(offset: Offset(dx, 0), child: child);
      },
      child: widget.child,
    );
  }
}

/// Spring-like scale + fade entrance for dialogs.
class AnimatedDialogEntrance extends StatefulWidget {
  const AnimatedDialogEntrance({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  State<AnimatedDialogEntrance> createState() => _AnimatedDialogEntranceState();
}

class _AnimatedDialogEntranceState extends State<AnimatedDialogEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 240),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (CodeLogMotion.isReduced(context)) {
      _controller.value = 1.0;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (CodeLogMotion.isReduced(context)) {
      return widget.child;
    }
    final curved = CurvedAnimation(
      parent: _controller,
      curve: CodeLogMotion.springCurve,
    );
    return FadeTransition(
      opacity: CurvedAnimation(
        parent: _controller,
        curve: CodeLogMotion.standardCurve,
      ),
      child: ScaleTransition(
        scale: Tween<double>(begin: 0.93, end: 1.0).animate(curved),
        child: widget.child,
      ),
    );
  }
}

/// GitHub-dark skeleton shimmer loading layout shown during initial DB hydration.
class SkeletonLoadingView extends StatefulWidget {
  const SkeletonLoadingView({super.key});

  @override
  State<SkeletonLoadingView> createState() => _SkeletonLoadingViewState();
}

class _SkeletonLoadingViewState extends State<SkeletonLoadingView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (CodeLogMotion.shouldLoop(context)) {
      _controller.repeat();
    } else {
      _controller.value = 0.5;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = _controller.value;
        final highlight = Color.lerp(
          CodeLogColors.surfaceElevated,
          CodeLogColors.surfaceHighlight,
          0.5 + 0.5 * math.sin(t * math.pi * 2),
        )!;

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              _SkeletonCard(height: 112, pulseColor: highlight),
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  Expanded(
                    child: _SkeletonCard(height: 82, pulseColor: highlight),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _SkeletonCard(height: 82, pulseColor: highlight),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _SkeletonCard(height: 132, pulseColor: highlight),
              const SizedBox(height: 16),
              _SkeletonCard(height: 68, pulseColor: highlight),
              const SizedBox(height: 8),
              _SkeletonCard(height: 68, pulseColor: highlight),
            ],
          ),
        );
      },
    );
  }
}

class _SkeletonCard extends StatelessWidget {
  const _SkeletonCard({
    required this.height,
    required this.pulseColor,
  });

  final double height;
  final Color pulseColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: CodeLogColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: CodeLogColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Container(
            height: 12,
            width: 140,
            decoration: BoxDecoration(
              color: pulseColor,
              borderRadius: BorderRadius.circular(6),
            ),
          ),
          const SizedBox(height: 10),
          Container(
            height: 10,
            width: double.infinity,
            decoration: BoxDecoration(
              color: pulseColor.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(6),
            ),
          ),
        ],
      ),
    );
  }
}
