import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/widgets.dart';

import 'package:the_game/features/battles/engine/presentation/widgets/feedback/reduced_motion.dart';

/// Pops [child] in when it first shows: from [fromScale] up past [overshootScale] and back to its
/// own size over [duration], fading in at the start («الإجابة معاك!»: 0.6 → 1.08 → 1 in 350 ms).
/// [startTurns] adds a small turn into place, as a ✕ badge lands. Under reduced motion, or with
/// [isAnimated] false (a moment already shown), [child] shows at rest.
class PopIn extends StatefulWidget {
  const PopIn({
    required this.child,
    this.fromScale = 0.6,
    this.overshootScale = 1.08,
    this.duration = const Duration(milliseconds: 350),
    this.startTurns = 0,
    this.isAnimated = true,
    super.key,
  });

  final Widget child;
  final double fromScale;
  final double overshootScale;
  final Duration duration;

  /// The turn it starts from, in full turns (−0.1 is a tenth of a turn back).
  final double startTurns;
  final bool isAnimated;

  @override
  State<PopIn> createState() => _PopInState();
}

class _PopInState extends State<PopIn> with SingleTickerProviderStateMixin {
  /// The share of the time spent growing to the overshoot; the rest settles back.
  static const _riseShare = 0.6;

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  );
  bool _hasStarted = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_hasStarted) return;
    _hasStarted = true;
    if (widget.isAnimated && !isReducedMotionOn(context)) {
      _controller.forward();
    } else {
      _controller.value = 1;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  double _findScaleAt(double progress) {
    if (progress < _riseShare) {
      final rise = Curves.easeOut.transform(progress / _riseShare);
      return lerpDouble(widget.fromScale, widget.overshootScale, rise)!;
    }
    final settle = Curves.easeInOut.transform(
      (progress - _riseShare) / (1 - _riseShare),
    );
    return lerpDouble(widget.overshootScale, 1, settle)!;
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    child: widget.child,
    // The same three wrappers at rest too, so a stateful child is never rebuilt from scratch.
    builder: (context, child) {
      final progress = _controller.value;
      final turnLeft = 1 - Curves.easeOut.transform(progress);
      return Opacity(
        opacity: (progress * 4).clamp(0.0, 1.0),
        child: Transform.rotate(
          angle: widget.startTurns * 2 * math.pi * turnLeft,
          child: Transform.scale(scale: _findScaleAt(progress), child: child),
        ),
      );
    },
  );
}
