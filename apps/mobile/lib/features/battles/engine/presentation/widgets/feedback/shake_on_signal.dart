import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'package:the_game/features/battles/engine/presentation/widgets/feedback/reduced_motion.dart';

/// Shakes [child] side to side once (250 ms) each time [signal] changes to a new non-null value:
/// the buzzer when the rival got there first, the answer bar after a wrong answer. A new signal
/// is a new server event (its sequence number, a round number); null means calm. Still under
/// reduced motion.
class ShakeOnSignal extends StatefulWidget {
  const ShakeOnSignal({
    required this.child,
    this.signal,
    this.distance = 8,
    this.duration = const Duration(milliseconds: 250),
    super.key,
  });

  final Widget child;
  final Object? signal;

  /// How far it moves to each side at first, in logical pixels.
  final double distance;
  final Duration duration;

  @override
  State<ShakeOnSignal> createState() => _ShakeOnSignalState();
}

class _ShakeOnSignalState extends State<ShakeOnSignal>
    with SingleTickerProviderStateMixin {
  /// Back and forth this many times in one shake.
  static const _swings = 2;

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  );

  @override
  void didUpdateWidget(ShakeOnSignal oldWidget) {
    super.didUpdateWidget(oldWidget);
    final isNewSignal =
        widget.signal != null && widget.signal != oldWidget.signal;
    if (isNewSignal && !isReducedMotionOn(context)) {
      _controller.forward(from: 0);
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
      final progress = _controller.value;
      final swing = math.sin(progress * math.pi * 2 * _swings);
      final offset = swing * widget.distance * (1 - progress);
      return Transform.translate(offset: Offset(offset, 0), child: child);
    },
  );
}
