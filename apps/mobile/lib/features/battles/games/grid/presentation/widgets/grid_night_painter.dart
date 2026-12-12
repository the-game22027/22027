import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/design/worlds/design_space.dart';
import 'package:the_game/features/battles/games/grid/presentation/widgets/grid_night_world.dart';

/// Paints [GridNightWorld] like a match poster: one giant X in my colour cut by the top corner,
/// one giant O in the rival's colour cut by the bottom corner, thick flat strokes, nothing in
/// the middle where the board sits. Still: nothing drifts or glows.
class GridNightPainter extends CustomPainter {
  const GridNightPainter({required this.look, this.isRightToLeft = false});

  final GridNightLook look;

  /// Mirrors the poster, so my X stays on my side of the scoreboard (the start side).
  final bool isRightToLeft;

  @override
  void paint(Canvas canvas, Size size) {
    final space = DesignSpace(size);
    Offset onMySide(double x, double y) =>
        space.point(isRightToLeft ? 390 - x : x, y);
    // A little light from above, so the night has a top and a bottom.
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            NightMatchColors.raised.withValues(alpha: 0.55),
            NightMatchColors.pitchNight.withValues(alpha: 0),
          ],
          stops: const [0, 0.45],
        ).createShader(Offset.zero & size),
    );
    final stroke = space.length(30);
    // My X, under the scoreboard and off the top start corner (the frosted glass shows it).
    final cross = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.butt
      ..color = NightMatchColors.accent.withValues(alpha: look.myMark);
    final xCentre = onMySide(30, 70);
    final arm = space.length(150);
    canvas
      ..drawLine(
        xCentre.translate(-arm, -arm),
        xCentre.translate(arm, arm),
        cross,
      )
      ..drawLine(
        xCentre.translate(arm, -arm),
        xCentre.translate(-arm, arm),
        cross,
      );
    // The rival's O, below the board and off the bottom end corner.
    canvas.drawArc(
      Rect.fromCircle(center: onMySide(372, 812), radius: space.length(150)),
      0,
      2 * math.pi,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = NightMatchColors.rival.withValues(alpha: look.rivalMark),
    );
  }

  @override
  bool shouldRepaint(GridNightPainter oldDelegate) =>
      oldDelegate.look != look || oldDelegate.isRightToLeft != isRightToLeft;
}
