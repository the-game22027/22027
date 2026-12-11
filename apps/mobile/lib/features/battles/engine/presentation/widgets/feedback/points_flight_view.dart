import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_typography.dart';

/// One «+N» on its way to a score: it pops in at [start], holds, then flies along a curve to
/// [end], shrinking and fading as it lands. [progress] runs from 0 to 1 over the whole flight.
class PointsFlightView extends StatelessWidget {
  const PointsFlightView({
    required this.progress,
    required this.points,
    required this.color,
    required this.start,
    required this.end,
    super.key,
  });

  final Animation<double> progress;
  final int points;
  final Color color;
  final Offset start;
  final Offset end;

  /// The share of the flight spent popping in, then holding still; the rest is the trip.
  static const popShare = 0.25;
  static const holdUntil = 0.6;

  static const _boxWidth = 200.0;
  static const _boxHeight = 96.0;

  @override
  Widget build(BuildContext context) {
    final style = context.matchText.digits.copyWith(
      fontSize: 72,
      height: 1,
      color: color,
      decoration: TextDecoration.none,
      fontFeatures: const [FontFeature.tabularFigures()],
      shadows: [Shadow(color: color.withValues(alpha: 0.6), blurRadius: 24)],
    );
    return AnimatedBuilder(
      animation: progress,
      builder: (context, child) {
        final t = progress.value;
        final position = _findPositionAt(t);
        return Positioned(
          left: position.dx - _boxWidth / 2,
          top: position.dy - _boxHeight / 2,
          width: _boxWidth,
          height: _boxHeight,
          child: Opacity(
            opacity: _findOpacityAt(t),
            child: Transform.scale(scale: _findScaleAt(t), child: child),
          ),
        );
      },
      child: Center(
        child: Text(
          '+$points',
          textDirection: TextDirection.ltr,
          maxLines: 1,
          style: style,
        ),
      ),
    );
  }

  /// Still at [start] until the hold ends, then along a curve that rises before it drops in.
  Offset _findPositionAt(double t) {
    if (t <= holdUntil) return start;
    final trip = Curves.easeInOutCubic.transform(
      (t - holdUntil) / (1 - holdUntil),
    );
    final control = Offset(
      (start.dx + end.dx) / 2,
      start.dy - (start.dy - end.dy).abs() * 0.35,
    );
    final a = Offset.lerp(start, control, trip)!;
    final b = Offset.lerp(control, end, trip)!;
    return Offset.lerp(a, b, trip)!;
  }

  /// 0.6 → 1.1 → 1 while popping in, then 1 → 0.35 on the trip.
  double _findScaleAt(double t) {
    if (t < popShare) {
      final pop = t / popShare;
      return pop < 0.65
          ? lerpDouble(0.6, 1.1, Curves.easeOut.transform(pop / 0.65))!
          : lerpDouble(1.1, 1, (pop - 0.65) / 0.35)!;
    }
    if (t <= holdUntil) return 1;
    return lerpDouble(1, 0.35, (t - holdUntil) / (1 - holdUntil))!;
  }

  double _findOpacityAt(double t) {
    if (t < popShare * 0.4) return t / (popShare * 0.4);
    if (t > 0.9) return (1 - t) / 0.1;
    return 1;
  }
}
