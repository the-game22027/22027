import 'dart:ui';
import 'package:the_game/core/design/games/art/art_pen.dart';
import 'package:the_game/core/design/night_match_colors.dart';

/// GRID (artboard `GameArt`, game grid): a chalk 3×3 board; X, O, X land in turn and the win line
/// is drawn through them.
void paintGridScene(ArtPen pen, double t, Color accent) {
  final canvas = pen.canvas;
  final chalk = ArtPen.stroke(accent.withValues(alpha: 0.45), 3);
  canvas
    ..drawLine(const Offset(175, 40), const Offset(175, 160), chalk)
    ..drawLine(const Offset(215, 40), const Offset(215, 160), chalk)
    ..drawLine(const Offset(135, 80), const Offset(255, 80), chalk)
    ..drawLine(const Offset(135, 120), const Offset(255, 120), chalk);
  for (final x in const [155.0, 195.0, 235.0]) {
    pen.roundRect(
      Rect.fromCenter(center: Offset(x, 26), width: 30, height: 6),
      3,
      ArtPen.fill(accent.withValues(alpha: 0.3)),
    );
  }
  void cross(Offset center, double alpha) {
    final paint = ArtPen.stroke(accent.withValues(alpha: alpha), 5);
    canvas
      ..drawLine(
        center - const Offset(12, 12),
        center + const Offset(12, 12),
        paint,
      )
      ..drawLine(
        center + const Offset(12, -12),
        center - const Offset(12, -12),
        paint,
      );
  }

  cross(const Offset(155, 60), clueOpacityAt(t));
  canvas.drawCircle(
    const Offset(195, 100),
    13,
    ArtPen.stroke(
      NightMatchColors.rival.withValues(
        alpha: clueOpacityAt(shiftLoopTime(t, 0.125)),
      ),
      5,
    ),
  );
  cross(const Offset(235, 140), clueOpacityAt(shiftLoopTime(t, 0.25)));
  final drawn = easeBetween(shiftLoopTime(t, 0.375), 0, 0.6);
  if (drawn > 0) {
    canvas.drawLine(
      const Offset(140, 45),
      Offset.lerp(const Offset(140, 45), const Offset(250, 155), drawn)!,
      ArtPen.stroke(NightMatchColors.accent, 4),
    );
  }
}
