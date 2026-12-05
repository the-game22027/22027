import 'dart:ui';
import 'package:the_game/core/design/games/art/art_pen.dart';
import 'package:the_game/core/design/night_match_colors.dart';

/// UNDERCOVER (game whoHolds): face-down cards on the table; one lifts and flips to show a shirt.
void paintUndercoverScene(ArtPen pen, double t, Color accent) {
  final canvas = pen.canvas;
  canvas.drawOval(
    Rect.fromCenter(center: const Offset(195, 176), width: 340, height: 40),
    ArtPen.fill(accent.withValues(alpha: 0.08)),
  );
  for (final (rect, degrees) in const [
    (Rect.fromLTWH(70, 82, 58, 80), -10.0),
    (Rect.fromLTWH(134, 76, 58, 80), -3.0),
    (Rect.fromLTWH(262, 82, 58, 80), 10.0),
  ]) {
    pen
      ..turnedRect(rect, 9, degrees, ArtPen.fill(NightMatchColors.raisedHigh))
      ..turnedRect(rect, 9, degrees, ArtPen.stroke(NightMatchColors.line, 1.5))
      ..turnedRect(
        rect.deflate(14),
        4,
        degrees,
        ArtPen.stroke(accent.withValues(alpha: 0.35), 1.5),
      );
  }
  final flip = t < 0.3
      ? 1.0
      : t < 0.45
      ? 1 - 0.95 * easeBetween(t, 0.3, 0.45)
      : t < 0.6
      ? 0.05 + 0.95 * easeBetween(t, 0.45, 0.6)
      : 1.0;
  final lift = t < 0.3
      ? 0.0
      : t < 0.6
      ? -14 * easeBetween(t, 0.3, 0.6)
      : t < 0.9
      ? -14.0
      : -14 * (1 - easeBetween(t, 0.9, 1));
  canvas
    ..save()
    ..translate(227, 106 + lift)
    ..scale(flip, 1);
  const card = Rect.fromLTWH(-29, -40, 58, 80);
  pen
    ..roundRect(
      card,
      9,
      ArtPen.fill(Color.lerp(accent, NightMatchColors.pitchNight, 0.82)!),
    )
    ..roundRect(card, 9, ArtPen.stroke(accent, 2));
  canvas
    ..drawPath(ArtPen.shirt(const Offset(0, 0), 40), ArtPen.fill(accent))
    ..restore();
  final eye = ArtPen.stroke(
    NightMatchColors.chalk.withValues(alpha: 0.35 + 0.55 * breathe(t)),
    2.2,
  );
  canvas
    ..drawPath(
      Path()
        ..moveTo(176, 36)
        ..quadraticBezierTo(195, 20, 214, 36)
        ..quadraticBezierTo(195, 52, 176, 36),
      eye,
    )
    ..drawCircle(const Offset(195, 36), 5, ArtPen.fill(eye.color));
}
