import 'dart:ui';
import 'package:the_game/core/design/games/art/art_pen.dart';
import 'package:the_game/core/design/night_match_colors.dart';

/// ONE-TWO (artboard `GameArt`, game oneTwo): two players and the ball going back and forth.
void paintOneTwoScene(ArtPen pen, double t, Color accent) {
  final canvas = pen.canvas;
  const from = Offset(100, 120);
  const bend = Offset(195, 30);
  const to = Offset(290, 120);
  final arc = Path()
    ..moveTo(from.dx, from.dy)
    ..quadraticBezierTo(bend.dx, bend.dy, to.dx, to.dy);
  for (final metric in arc.computeMetrics()) {
    for (var at = 0.0; at < metric.length; at += 14) {
      canvas.drawPath(
        metric.extractPath(at, at + 6),
        ArtPen.stroke(accent.withValues(alpha: 0.35), 2.5),
      );
    }
  }
  final mine = ArtPen.shirt(const Offset(100, 146), 68);
  final theirs = ArtPen.shirt(const Offset(290, 146), 68);
  canvas
    ..drawPath(mine, ArtPen.fill(accent))
    ..drawPath(theirs, ArtPen.fill(NightMatchColors.track))
    ..drawPath(theirs, ArtPen.stroke(accent, 1.5));
  for (final x in const [100.0, 290.0]) {
    pen.roundRect(
      Rect.fromCenter(center: Offset(x, 192), width: 34, height: 6),
      3,
      ArtPen.fill(NightMatchColors.muted.withValues(alpha: 0.6)),
    );
  }
  final pass = repeatLoopTime(t, 2);
  final along = pass < 0.5
      ? easeBetween(pass, 0, 0.5)
      : 1 - easeBetween(pass, 0.5, 1);
  final ball = Offset(
    _quadratic(from.dx, bend.dx, to.dx, along),
    _quadratic(from.dy, bend.dy, to.dy, along),
  );
  canvas
    ..drawCircle(ball, 10, ArtPen.fill(NightMatchColors.ink))
    ..drawCircle(ball, 10, ArtPen.stroke(NightMatchColors.pitchNight));
}

double _quadratic(double start, double control, double end, double u) =>
    (1 - u) * (1 - u) * start + 2 * (1 - u) * u * control + u * u * end;
