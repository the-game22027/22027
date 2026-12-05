import 'dart:ui';
import 'package:the_game/core/design/games/art/art_pen.dart';
import 'package:the_game/core/design/night_match_colors.dart';

/// TRAP (game mines): a field of hidden tiles; one is a mine that pulses, a safe one and a flag.
void paintMinesScene(ArtPen pen, double t, Color accent) {
  final canvas = pen.canvas;
  for (var row = 0; row < 3; row++) {
    for (var column = 0; column < 5; column++) {
      final tile = Rect.fromLTWH(90 + column * 42.0, 40 + row * 42.0, 36, 36);
      pen
        ..roundRect(tile, 7, ArtPen.fill(NightMatchColors.raised))
        ..roundRect(tile, 7, ArtPen.stroke(NightMatchColors.faintLine, 1));
    }
  }
  const safe = Rect.fromLTWH(132, 40, 36, 36);
  pen
    ..roundRect(
      safe,
      7,
      ArtPen.fill(NightMatchColors.right.withValues(alpha: 0.18)),
    )
    ..roundRect(safe, 7, ArtPen.stroke(NightMatchColors.right, 1));
  canvas.drawPath(
    Path()..addPolygon(const [
      Offset(262, 150),
      Offset(262, 130),
      Offset(278, 136),
      Offset(262, 142),
    ], false),
    ArtPen.stroke(NightMatchColors.yellowCard, 2.5),
  );
  const mine = Rect.fromLTWH(174, 82, 36, 36);
  pen
    ..roundRect(mine, 7, ArtPen.fill(accent.withValues(alpha: 0.25)))
    ..roundRect(mine, 7, ArtPen.stroke(accent, 1));
  final pulse = repeatLoopTime(t, 2);
  canvas.drawCircle(
    mine.center,
    16 * (0.7 + 1.6 * pulse),
    ArtPen.stroke(accent.withValues(alpha: 0.75 * (1 - pulse))),
  );
  final glow = 0.35 + 0.55 * breathe(pulse);
  final spikes = ArtPen.stroke(accent.withValues(alpha: glow), 2.5);
  canvas
    ..drawCircle(mine.center, 8, ArtPen.fill(accent.withValues(alpha: glow)))
    ..drawLine(
      mine.center + const Offset(0, -14),
      mine.center + const Offset(0, -10),
      spikes,
    )
    ..drawLine(
      mine.center + const Offset(0, 10),
      mine.center + const Offset(0, 14),
      spikes,
    )
    ..drawLine(
      mine.center + const Offset(-14, 0),
      mine.center + const Offset(-10, 0),
      spikes,
    )
    ..drawLine(
      mine.center + const Offset(10, 0),
      mine.center + const Offset(14, 0),
      spikes,
    );
}
