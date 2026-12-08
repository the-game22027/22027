import 'dart:math' as math;
import 'dart:ui';
import 'package:the_game/core/design/games/art/art_pen.dart';
import 'package:the_game/core/design/night_match_colors.dart';

/// SOLO (game exclusive): a row of answer cards in the dark; only one gets the spotlight.
void paintSoloScene(ArtPen pen, double t, Color accent) {
  final canvas = pen.canvas;
  final light = 0.35 + 0.55 * breathe(repeatLoopTime(t, 2));
  canvas.drawPath(
    Path()..addPolygon(const [
      Offset(180, 0),
      Offset(210, 0),
      Offset(250, 170),
      Offset(140, 170),
    ], true),
    Paint()
      ..shader = Gradient.linear(const Offset(0, 0), const Offset(0, 170), [
        accent.withValues(alpha: 0.5 * light),
        accent.withValues(alpha: 0),
      ]),
  );
  final cross = ArtPen.stroke(
    NightMatchColors.wrong.withValues(alpha: 0.7),
    2.5,
  );
  for (final x in const [54.0, 108.0, 236.0, 290.0]) {
    final card = Rect.fromLTWH(x, 96, 46, 66);
    pen
      ..roundRect(card, 8, ArtPen.fill(NightMatchColors.raised))
      ..roundRect(card, 8, ArtPen.stroke(NightMatchColors.faintLine, 1));
    canvas
      ..drawLine(
        card.center - const Offset(8, 8),
        card.center + const Offset(8, 8),
        cross,
      )
      ..drawLine(
        card.center + const Offset(8, -8),
        card.center - const Offset(8, -8),
        cross,
      );
  }
  final lift = -4 * breathe(repeatLoopTime(t, 2));
  final card = Rect.fromLTWH(164, 86 + lift, 62, 80);
  pen
    ..roundRect(
      card,
      10,
      ArtPen.fill(Color.lerp(accent, NightMatchColors.pitchNight, 0.85)!),
    )
    ..roundRect(card, 10, ArtPen.stroke(accent, 2.5));
  canvas.drawPath(
    Path()..addPolygon([
      for (var point = 0; point < 10; point++)
        Offset(195, 124 + lift) +
            Offset.fromDirection(
              -math.pi / 2 + point * math.pi / 5,
              point.isEven ? 15 : 6.5,
            ),
    ], true),
    ArtPen.fill(accent),
  );
}
