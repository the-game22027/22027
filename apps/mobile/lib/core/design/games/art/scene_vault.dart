import 'dart:math' as math;
import 'dart:ui';
import 'package:the_game/core/design/games/art/art_pen.dart';
import 'package:the_game/core/design/night_match_colors.dart';

/// VAULT (artboard `GameArt`, game vault): the safe door's dial turns while the code fills in.
void paintVaultScene(ArtPen pen, double t, Color accent) {
  final canvas = pen.canvas;
  const door = Offset(262, 100);
  canvas
    ..drawCircle(door, 76, ArtPen.fill(NightMatchColors.raised))
    ..drawCircle(door, 76, ArtPen.stroke(accent.withValues(alpha: 0.35), 3))
    ..drawCircle(door, 62, ArtPen.stroke(accent.withValues(alpha: 0.12), 10))
    ..save()
    ..translate(door.dx, door.dy)
    ..rotate(2 * math.pi * easeBetween(t, 0, 1))
    ..drawCircle(Offset.zero, 34, ArtPen.fill(NightMatchColors.raisedHigh))
    ..drawCircle(Offset.zero, 34, ArtPen.stroke(accent, 2.5));
  for (var tick = 0; tick < 4; tick++) {
    final direction = Offset.fromDirection(tick * math.pi / 2, 1);
    canvas.drawLine(direction * 32, direction * 24, ArtPen.stroke(accent));
  }
  canvas
    ..drawLine(
      Offset.zero,
      const Offset(0, -26),
      ArtPen.stroke(NightMatchColors.right, 3),
    )
    ..restore();
  const digits = ['7', '3', '1'];
  for (var box = 0; box < 4; box++) {
    final rect = Rect.fromLTWH(50 + box * 34.0, 74, 30, 44);
    pen
      ..roundRect(rect, 6, ArtPen.fill(NightMatchColors.card))
      ..roundRect(
        rect,
        6,
        ArtPen.stroke(
          NightMatchColors.right.withValues(alpha: box == 3 ? 1 : 0.5),
          1,
        ),
      );
    if (box < 3) {
      final shown = box == 0 ? 1.0 : clueOpacityAt(shiftLoopTime(t, box / 6));
      pen.text(
        digits[box],
        rect.center,
        size: 26,
        color: NightMatchColors.right.withValues(alpha: shown),
      );
    } else if (repeatLoopTime(t, 5) < 0.5) {
      canvas.drawRect(
        Rect.fromLTWH(rect.left + 8, 108, 14, 3),
        ArtPen.fill(NightMatchColors.right),
      );
    }
  }
}
