import 'dart:ui';
import 'package:the_game/core/design/games/art/art_pen.dart';
import 'package:the_game/core/design/night_match_colors.dart';

/// THREAD (game thread): five rooms on one thread; the thread is drawn through them in turn.
void paintThreadScene(ArtPen pen, double t, Color accent) {
  final canvas = pen.canvas;
  final thread = Path()
    ..moveTo(60, 120)
    ..cubicTo(97, 40, 133, 40, 124, 100)
    ..cubicTo(115, 160, 188, 160, 197, 90)
    ..cubicTo(206, 20, 261, 30, 261, 110)
    ..cubicTo(261, 170, 316, 150, 330, 80);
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
    Offset(60, 120),
    Offset(124, 100),
    Offset(197, 90),
    Offset(261, 110),
    Offset(330, 80),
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
