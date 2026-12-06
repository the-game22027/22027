import 'dart:math' as math;
import 'dart:ui';
import 'package:the_game/core/design/games/art/art_pen.dart';
import 'package:the_game/core/design/night_match_colors.dart';

/// RADAR (game radar): the sweep turns, and each blip lights as the sweep passes it.
void paintRadarScene(ArtPen pen, double t, Color accent) {
  final canvas = pen.canvas;
  const center = Offset(195, 100);
  final rings = ArtPen.stroke(accent.withValues(alpha: 0.25), 1.5);
  for (final radius in const [30.0, 60.0, 90.0]) {
    canvas.drawCircle(center, radius, rings);
  }
  canvas
    ..drawLine(const Offset(105, 100), const Offset(285, 100), rings)
    ..drawLine(const Offset(195, 10), const Offset(195, 190), rings);
  final sweep = 2 * math.pi * t - math.pi / 2;
  final wedge = Rect.fromCircle(center: center, radius: 90);
  canvas
    ..drawArc(
      wedge,
      sweep - 0.6,
      0.6,
      true,
      ArtPen.fill(accent.withValues(alpha: 0.28)),
    )
    ..drawLine(
      center,
      center + Offset.fromDirection(sweep, 90),
      ArtPen.stroke(accent, 2),
    );
  const blips = [
    Offset(240, 62),
    Offset(150, 140),
    Offset(232, 150),
    Offset(160, 58),
  ];
  for (var index = 0; index < blips.length; index++) {
    final angle = (blips[index] - center).direction;
    final behind = (sweep - angle) % (2 * math.pi);
    final light = (1 - behind / (math.pi * 1.2)).clamp(0.15, 1.0);
    final color = index == blips.length - 1
        ? NightMatchColors.yellowCard
        : accent;
    canvas.drawCircle(
      blips[index],
      index == blips.length - 1 ? 7 : 5,
      ArtPen.fill(color.withValues(alpha: light)),
    );
  }
}
