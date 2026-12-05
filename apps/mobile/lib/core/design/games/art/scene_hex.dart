import 'dart:ui';
import 'package:the_game/core/design/games/art/art_pen.dart';
import 'package:the_game/core/design/night_match_colors.dart';

/// HEX (game hex): a honeycomb; a path of cells lights up from one side to the other.
void paintHexScene(ArtPen pen, double t, Color accent) {
  final canvas = pen.canvas;
  const cells = [
    Offset(110, 65),
    Offset(150, 65),
    Offset(240, 65),
    Offset(280, 65),
    Offset(130, 100),
    Offset(260, 100),
    Offset(110, 135),
    Offset(190, 135),
    Offset(280, 135),
  ];
  for (final center in cells) {
    final cell = ArtPen.hexagon(center, 22);
    canvas
      ..drawPath(cell, ArtPen.fill(NightMatchColors.raised))
      ..drawPath(cell, ArtPen.stroke(NightMatchColors.line, 1.5));
  }
  const path = [
    Offset(90, 100),
    Offset(170, 100),
    Offset(195, 65),
    Offset(220, 100),
    Offset(300, 100),
  ];
  for (var index = 0; index < path.length; index++) {
    final light =
        0.35 +
        0.55 * breathe(shiftLoopTime(repeatLoopTime(t, 2), index * 0.13));
    final cell = ArtPen.hexagon(path[index], 22);
    canvas
      ..drawPath(cell, ArtPen.fill(accent.withValues(alpha: 0.28 * light)))
      ..drawPath(cell, ArtPen.stroke(accent.withValues(alpha: light), 2))
      ..drawCircle(
        path[index],
        4,
        ArtPen.fill(NightMatchColors.ink.withValues(alpha: light)),
      );
  }
}
