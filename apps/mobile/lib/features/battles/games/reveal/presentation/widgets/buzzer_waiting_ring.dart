import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/feedback/reduced_motion.dart';

/// A thin arc turning around the buzzer after my press, until the server names who holds the
/// buzz: the press was felt, the result is not known yet. Still under reduced motion.
class BuzzerWaitingRing extends StatefulWidget {
  const BuzzerWaitingRing({required this.diameter, super.key});

  final double diameter;

  @override
  State<BuzzerWaitingRing> createState() => _BuzzerWaitingRingState();
}

class _BuzzerWaitingRingState extends State<BuzzerWaitingRing>
    with SingleTickerProviderStateMixin {
  late final AnimationController _turn = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (isReducedMotionOn(context)) {
      _turn.stop();
    } else if (!_turn.isAnimating) {
      _turn.repeat();
    }
  }

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: CustomPaint(
      size: Size.square(widget.diameter),
      painter: _ArcPainter(_turn),
    ),
  );
}

class _ArcPainter extends CustomPainter {
  _ArcPainter(this.turn) : super(repaint: turn);

  final Animation<double> turn;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..color = NightMatchColors.accent;
    final bounds = (Offset.zero & size).deflate(2);
    final start = turn.value * 2 * math.pi - math.pi / 2;
    canvas
      ..drawArc(
        bounds,
        0,
        2 * math.pi,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4
          ..color = NightMatchColors.accent.withValues(alpha: 0.18),
      )
      ..drawArc(bounds, start, math.pi * 0.6, false, paint);
  }

  @override
  bool shouldRepaint(_ArcPainter oldDelegate) => false;
}
