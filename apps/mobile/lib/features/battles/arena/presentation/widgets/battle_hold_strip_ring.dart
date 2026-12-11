import 'package:flutter/material.dart';

import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/server_clock_ticker.dart';

/// Remembers the longest countdown seen for [deadlineAt] and rebuilds as the
/// server clock moves, so the ring starts full and shrinks.
class BattleHoldCountdown extends StatefulWidget {
  const BattleHoldCountdown({
    required this.deadlineAt,
    required this.builder,
    super.key,
  });

  final DateTime deadlineAt;
  final Widget Function(BuildContext context, int secondsLeft, double fraction)
  builder;

  @override
  State<BattleHoldCountdown> createState() => _BattleHoldCountdownState();
}

class _BattleHoldCountdownState extends State<BattleHoldCountdown> {
  int _totalSeconds = 0;

  @override
  void didUpdateWidget(BattleHoldCountdown oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.deadlineAt != widget.deadlineAt) _totalSeconds = 0;
  }

  @override
  Widget build(BuildContext context) => ServerClockTicker(
    builder: (context, serverNow) {
      final secondsLeft = countSecondsLeft(widget.deadlineAt, serverNow);
      if (secondsLeft > _totalSeconds) _totalSeconds = secondsLeft;
      final fraction = (_totalSeconds == 0 ? 0.0 : secondsLeft / _totalSeconds)
          .clamp(0.0, 1.0)
          .toDouble();
      return widget.builder(context, secondsLeft, fraction);
    },
  );
}

/// A thin stadium stroke around the continue pill. [fraction] is the seconds
/// still left over the whole hold.
class BattleHoldRingPainter extends CustomPainter {
  const BattleHoldRingPainter({required this.fraction, required this.color});

  final double fraction;
  final Color color;

  static const strokeWidth = 2.0;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final stadium = RRect.fromRectAndRadius(
      rect.deflate(strokeWidth / 2),
      Radius.circular(size.height / 2),
    );
    canvas.drawRRect(
      stadium,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..color = NightMatchColors.faintLine,
    );
    if (fraction <= 0) return;
    final metric = (Path()..addRRect(stadium)).computeMetrics().firstOrNull;
    if (metric == null) return;
    canvas.drawPath(
      metric.extractPath(0, metric.length * fraction),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(BattleHoldRingPainter oldDelegate) =>
      oldDelegate.fraction != fraction || oldDelegate.color != color;
}
