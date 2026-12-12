import 'package:flutter/widgets.dart';

import 'package:the_game/features/battles/engine/presentation/widgets/feedback/reduced_motion.dart';

/// [child] growing in and fading in after [order] earlier items, [step] apart: a code's digits,
/// a list's rows. With [isAnimated] false (a moment already shown) or reduced motion, at rest.
class StaggeredPop extends StatelessWidget {
  const StaggeredPop({
    required this.order,
    required this.child,
    this.step = const Duration(milliseconds: 120),
    this.fromScale = 0.6,
    this.isAnimated = true,
    super.key,
  });

  final int order;
  final Widget child;
  final Duration step;
  final double fromScale;
  final bool isAnimated;

  static const _pop = Duration(milliseconds: 360);

  @override
  Widget build(BuildContext context) {
    if (!isAnimated || isReducedMotionOn(context)) return child;
    final total = _pop + step * order;
    final start = (step * order).inMicroseconds / total.inMicroseconds;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: total,
      curve: Interval(start, 1, curve: Curves.easeOutBack),
      builder: (context, t, child) => Opacity(
        opacity: t.clamp(0.0, 1.0),
        child: Transform.scale(
          scale: fromScale + (1 - fromScale) * t,
          child: child,
        ),
      ),
      child: child,
    );
  }
}
