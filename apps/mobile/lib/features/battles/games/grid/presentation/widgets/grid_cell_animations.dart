import 'package:flutter/material.dart';

import 'package:the_game/features/battles/engine/presentation/widgets/feedback/reduced_motion.dart';

/// A claim pops the cell into its owner's colour (games UX pass §11.1). Only the owner changing
/// animates, never a selection or a miss; both faces fill the cell while they cross.
class GridClaimPop extends StatelessWidget {
  const GridClaimPop({required this.owner, required this.child, super.key});

  final String? owner;
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: findMotionDuration(context, const Duration(milliseconds: 380)),
    switchInCurve: Curves.easeOutBack,
    layoutBuilder: (current, previous) =>
        Stack(fit: StackFit.expand, children: [...previous, ?current]),
    transitionBuilder: (child, animation) => FadeTransition(
      opacity: animation,
      child: ScaleTransition(
        scale: Tween(begin: 0.55, end: 1.0).animate(animation),
        child: child,
      ),
    ),
    child: KeyedSubtree(key: ValueKey(owner), child: child),
  );
}

/// A winning cell growing a little and settling, after the cells before it in the line.
class GridWinPop extends StatelessWidget {
  const GridWinPop({required this.order, required this.child, super.key});

  final int order;
  final Widget child;

  static const _step = Duration(milliseconds: 140);
  static const _pop = Duration(milliseconds: 380);

  @override
  Widget build(BuildContext context) {
    final total = _pop + _step * order;
    final start = (_step * order).inMilliseconds / total.inMilliseconds;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: findMotionDuration(context, total),
      curve: Interval(start, 1),
      builder: (context, t, child) => Transform.scale(
        // Up to 1.1 halfway, back to its own size.
        scale: 1 + 0.1 * Curves.easeOut.transform(1 - (2 * t - 1).abs()),
        child: child,
      ),
      child: child,
    );
  }
}

/// A cell outside the winning line, fading back to 45 %.
class GridFadeBack extends StatelessWidget {
  const GridFadeBack({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 1, end: 0.45),
    duration: findMotionDuration(context, const Duration(milliseconds: 400)),
    curve: Curves.easeOut,
    builder: (context, opacity, child) =>
        Opacity(opacity: opacity, child: child),
    child: child,
  );
}
