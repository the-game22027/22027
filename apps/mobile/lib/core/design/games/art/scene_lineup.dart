import 'dart:ui';
import 'package:the_game/core/design/games/art/art_pen.dart';
import 'package:the_game/core/design/night_match_colors.dart';

/// FAKE XI (game lineup): a 4-3-3 on the half pitch; one of the eleven pulses red.
void paintLineupScene(ArtPen pen, double t, Color accent) {
  final canvas = pen.canvas;
  final lines = ArtPen.stroke(accent.withValues(alpha: 0.25));
  pen.roundRect(const Rect.fromLTWH(60, 14, 270, 172), 4, lines);
  canvas
    ..drawRect(const Rect.fromLTWH(140, 14, 110, 34), lines)
    ..drawArc(
      Rect.fromCircle(center: const Offset(195, 186), radius: 45),
      3.1416,
      3.1416,
      false,
      lines,
    );
  const players = [
    Offset(195, 168),
    Offset(105, 138),
    Offset(165, 142),
    Offset(225, 142),
    Offset(285, 138),
    Offset(135, 102),
    Offset(255, 102),
    Offset(115, 62),
    Offset(195, 52),
    Offset(275, 62),
  ];
  for (final player in players) {
    canvas.drawCircle(player, 7, ArtPen.fill(accent));
  }
  pen.glowCircle(
    const Offset(195, 98),
    26,
    NightMatchColors.wrong,
    0.35 + 0.55 * breathe(repeatLoopTime(t, 2)),
  );
  canvas.drawCircle(
    const Offset(195, 98),
    9,
    ArtPen.fill(NightMatchColors.wrong),
  );
  pen.text(
    '?',
    const Offset(195, 99),
    size: 14,
    color: NightMatchColors.ink,
    family: 'Lalezar',
    weight: FontWeight.w400,
  );
}
