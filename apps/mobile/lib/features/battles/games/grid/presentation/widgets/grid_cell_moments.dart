import 'dart:async';

import 'package:flutter/material.dart';

import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/feedback/reduced_motion.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/feedback/shake_on_signal.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/feedback/verdict_badge.dart';

/// What happens around one cell as the round goes on (games UX pass §11.1), in the style of
/// البازر: the selected cell breathes, the cell just claimed wears a ✓ in its owner's colour, a
/// wrong answer shakes the cell under a ✕, and the result's sample answers fade in one by one.
/// Every moment comes from a server event; reduced motion keeps the badges and drops the motion.
class GridCellMoments extends StatelessWidget {
  const GridCellMoments({
    required this.child,
    this.isSelected = false,
    this.claimColor,
    this.missSignal,
    this.sampleOrder,
    super.key,
  });

  final Widget child;
  final bool isSelected;

  /// The owner's colour when this is the cell just claimed; null for any other cell.
  final Color? claimColor;

  /// The `grid:missed` event naming this cell, while it is the last miss.
  final Object? missSignal;

  /// Where this cell's sample answer comes in the result's fade, or null.
  final int? sampleOrder;

  @override
  Widget build(BuildContext context) {
    var tile = child;
    if (sampleOrder case final order?) {
      tile = _FadeInInTurn(order: order, child: tile);
    }
    tile = ShakeOnSignal(signal: missSignal, child: tile);
    if (isSelected) tile = _BreathingGlow(child: tile);
    final claimColor = this.claimColor;
    return Stack(
      clipBehavior: Clip.none,
      fit: StackFit.expand,
      children: [
        tile,
        if (claimColor != null)
          PositionedDirectional(
            top: -6,
            end: -6,
            child: VerdictBadge(isRight: true, color: claimColor, size: 20),
          ),
        if (missSignal != null)
          const PositionedDirectional(
            top: -6,
            end: -6,
            child: VerdictBadge(isRight: false, size: 20),
          ),
      ],
    );
  }
}

/// The selected cell's light, breathing in and out while I pick my answer.
class _BreathingGlow extends StatefulWidget {
  const _BreathingGlow({required this.child});

  final Widget child;

  @override
  State<_BreathingGlow> createState() => _BreathingGlowState();
}

class _BreathingGlowState extends State<_BreathingGlow>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (isReducedMotionOn(context)) {
      _controller
        ..stop()
        ..value = 0.5;
    } else if (!_controller.isAnimating) {
      unawaited(_controller.repeat(reverse: true));
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    child: widget.child,
    builder: (context, child) {
      final breath = Curves.easeInOut.transform(_controller.value);
      return DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: NightMatchColors.accent.withValues(
                alpha: 0.18 + 0.32 * breath,
              ),
              blurRadius: 10 + 14 * breath,
            ),
          ],
        ),
        child: child,
      );
    },
  );
}

/// A sample answer fading in after the ones before it.
class _FadeInInTurn extends StatelessWidget {
  const _FadeInInTurn({required this.order, required this.child});

  final int order;
  final Widget child;

  static const _step = Duration(milliseconds: 90);
  static const _fade = Duration(milliseconds: 320);

  @override
  Widget build(BuildContext context) {
    final total = _fade + _step * order;
    final start = (_step * order).inMilliseconds / total.inMilliseconds;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: findMotionDuration(context, total),
      curve: Interval(start, 1, curve: Curves.easeOut),
      builder: (context, opacity, child) =>
          Opacity(opacity: opacity, child: child),
      child: child,
    );
  }
}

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
