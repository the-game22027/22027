import 'dart:ui';
import 'package:the_game/core/design/games/art/art_pen.dart';
import 'package:the_game/core/design/night_match_colors.dart';

/// THREAD (game thread): five rooms on one thread; the thread is drawn through them in turn.
void paintThreadScene(ArtPen pen, double t, Color accent) {
  final canvas = pen.canvas;
  final thread = Path()
    ..moveTo(50, 120)
    ..cubicTo(90, 40, 130, 40, 120, 100)
    ..cubicTo(110, 160, 190, 160, 200, 90)
    ..cubicTo(210, 20, 270, 30, 270, 110)
    ..cubicTo(270, 170, 330, 150, 345, 80);
  canvas.drawPath(thread, ArtPen.stroke(accent.withValues(alpha: 0.2), 3));
  final drawn = easeBetween(t, 0, 0.6);
  final fade = t < 0.9 ? 1.0 : 1 - (t - 0.9) / 0.1;
  for (final metric in thread.computeMetrics()) {
    canvas.drawPath(
      metric.extractPath(0, metric.length * drawn),
      ArtPen.stroke(accent.withValues(alpha: fade), 3),
    );
  }
  const rooms = [
    Offset(50, 120),
    Offset(120, 100),
    Offset(200, 90),
    Offset(270, 110),
    Offset(345, 80),
  ];
  for (var index = 0; index < rooms.length; index++) {
    final light = 0.35 + 0.55 * breathe(shiftLoopTime(t, index * 0.15));
    canvas
      ..drawCircle(rooms[index], 13, ArtPen.fill(NightMatchColors.raised))
      ..drawCircle(
        rooms[index],
        13,
        ArtPen.stroke(accent.withValues(alpha: light), 2.5),
      );
    pen.text(
      '${index + 1}',
      rooms[index],
      size: 13,
      color: NightMatchColors.ink,
    );
  }
}
