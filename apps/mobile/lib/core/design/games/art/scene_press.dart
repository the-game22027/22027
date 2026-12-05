import 'dart:math' as math;
import 'dart:ui';
import 'package:the_game/core/design/games/art/art_pen.dart';
import 'package:the_game/core/design/night_match_colors.dart';

/// PRESS (game highPress): condition cards slam onto the stack while the gauge swings.
void paintPressScene(ArtPen pen, double t, Color accent) {
  final canvas = pen.canvas;
  pen
    ..turnedRect(
      const Rect.fromLTWH(106, 96, 120, 70),
      10,
      -6,
      ArtPen.fill(NightMatchColors.raised),
    )
    ..turnedRect(
      const Rect.fromLTWH(110, 88, 120, 70),
      10,
      4,
      ArtPen.fill(NightMatchColors.raisedHigh),
    );
  final beat = repeatLoopTime(t, 2);
  final drop = beat < 0.35
      ? -90 * (1 - beat / 0.35)
      : beat < 0.42
      ? -4 * (beat - 0.35) / 0.07
      : beat < 0.48
      ? -4 * (0.48 - beat) / 0.06
      : 0.0;
  final shown = beat < 0.35
      ? beat / 0.35
      : beat < 0.85
      ? 1.0
      : 1 - (beat - 0.85) / 0.15;
  final card = Rect.fromLTWH(108, 78 + drop, 120, 70);
  pen
    ..roundRect(
      card,
      10,
      ArtPen.fill(NightMatchColors.track.withValues(alpha: shown)),
    )
    ..roundRect(card, 10, ArtPen.stroke(accent.withValues(alpha: shown), 2))
    ..roundRect(
      Rect.fromLTWH(120, card.top + 14, 64, 10),
      5,
      ArtPen.fill(accent.withValues(alpha: shown)),
    )
    ..roundRect(
      Rect.fromLTWH(120, card.top + 32, 92, 8),
      4,
      ArtPen.fill(NightMatchColors.chalk.withValues(alpha: 0.25 * shown)),
    )
    ..roundRect(
      Rect.fromLTWH(120, card.top + 46, 70, 8),
      4,
      ArtPen.fill(NightMatchColors.chalk.withValues(alpha: 0.25 * shown)),
    );
  final dial = Rect.fromCircle(center: const Offset(296, 140), radius: 44);
  canvas
    ..drawArc(
      dial,
      math.pi,
      math.pi,
      false,
      ArtPen.stroke(NightMatchColors.chalk.withValues(alpha: 0.15), 8),
    )
    ..drawArc(
      dial,
      -math.pi * 0.3,
      math.pi * 0.3,
      false,
      ArtPen.stroke(accent, 8),
    );
  final degrees = beat < 0.45
      ? -40 + 95 * easeBetween(beat, 0, 0.45)
      : beat < 0.6
      ? 55 - 10 * easeBetween(beat, 0.45, 0.6)
      : 45 - 85 * easeBetween(beat, 0.6, 1);
  final needle =
      const Offset(296, 140) +
      Offset.fromDirection((degrees - 90) * math.pi / 180, 36);
  canvas
    ..drawLine(
      const Offset(296, 140),
      needle,
      ArtPen.stroke(NightMatchColors.ink, 3),
    )
    ..drawCircle(const Offset(296, 140), 5, ArtPen.fill(NightMatchColors.ink));
}
