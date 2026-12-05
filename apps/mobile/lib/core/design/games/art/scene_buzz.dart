import 'package:flutter/painting.dart';
import 'package:the_game/core/design/games/art/art_pen.dart';
import 'package:the_game/core/design/night_match_colors.dart';

/// BUZZ (artboard `GameArt`, game buzz): the dome pressed again and again, its sound rings, bolts
/// that flicker and clue chips that appear one by one.
void paintBuzzScene(ArtPen pen, double t, Color accent) {
  final canvas = pen.canvas;
  final beat = repeatLoopTime(t, 2);
  pen.glowCircle(const Offset(195, 124), 215, accent, 0.32);
  for (var row = 1; row <= 4; row++) {
    canvas.drawLine(
      Offset(0, row * 40.0),
      Offset(ArtPen.stageWidth, row * 40.0),
      ArtPen.stroke(NightMatchColors.chalk.withValues(alpha: 0.05), 1),
    );
  }
  for (var ring = 0; ring < 3; ring++) {
    final phase = shiftLoopTime(beat, ring / 3);
    final grow = 0.7 + 1.6 * phase;
    canvas.drawOval(
      Rect.fromCenter(
        center: const Offset(195, 128),
        width: 88 * grow,
        height: 26 * grow,
      ),
      ArtPen.stroke(accent.withValues(alpha: 0.75 * (1 - phase))),
    );
  }
  canvas.drawOval(
    Rect.fromCenter(center: const Offset(195, 156), width: 156, height: 40),
    ArtPen.fill(NightMatchColors.studioNight),
  );
  canvas.drawOval(
    Rect.fromCenter(center: const Offset(195, 140), width: 148, height: 40),
    ArtPen.fill(NightMatchColors.raisedHigh),
  );
  final top = Rect.fromCenter(
    center: const Offset(195, 132),
    width: 148,
    height: 38,
  );
  canvas
    ..drawOval(top, ArtPen.fill(NightMatchColors.raised))
    ..drawOval(top, ArtPen.stroke(NightMatchColors.line, 1.5));
  final press = beat < 0.7
      ? 0.0
      : beat < 0.78
      ? (beat - 0.7) / 0.08 * 5
      : beat < 0.86
      ? (0.86 - beat) / 0.08 * 5
      : 0.0;
  final dome = Path()
    ..moveTo(143, 128 + press)
    ..quadraticBezierTo(143, 82 + press, 195, 80 + press)
    ..quadraticBezierTo(247, 82 + press, 247, 128 + press)
    ..quadraticBezierTo(247, 140 + press, 195, 141 + press)
    ..quadraticBezierTo(143, 140 + press, 143, 128 + press);
  canvas
    ..drawPath(
      dome,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color.lerp(accent, NightMatchColors.ink, 0.45)!,
            accent,
            Color.lerp(accent, NightMatchColors.pitchNight, 0.45)!,
          ],
          stops: const [0, 0.55, 1],
        ).createShader(const Rect.fromLTWH(143, 80, 104, 62)),
    )
    ..drawPath(
      Path()
        ..moveTo(160, 108 + press)
        ..quadraticBezierTo(166, 90 + press, 190, 88 + press),
      ArtPen.stroke(NightMatchColors.ink.withValues(alpha: 0.75), 5),
    );
  _paintBolt(pen, const Offset(84, 52), accent, _flicker(t, 0));
  _paintBolt(pen, const Offset(306, 46), accent, _flicker(t, 0.3));
  const chips = [
    Rect.fromLTWH(48, 132, 64, 24),
    Rect.fromLTWH(278, 128, 64, 24),
    Rect.fromLTWH(282, 164, 58, 24),
  ];
  for (var index = 0; index < chips.length; index++) {
    final shown = clueOpacityAt(shiftLoopTime(t, index * 0.25));
    if (shown == 0) continue;
    final chip = chips[index].shift(Offset(0, 6 * (1 - shown)));
    final isLast = index == chips.length - 1;
    pen
      ..roundRect(
        chip,
        12,
        ArtPen.fill(NightMatchColors.raised.withValues(alpha: shown)),
      )
      ..roundRect(
        chip,
        12,
        ArtPen.stroke(
          (isLast ? accent : NightMatchColors.line).withValues(alpha: shown),
          1,
        ),
      )
      ..roundRect(
        Rect.fromCenter(center: chip.center, width: chip.width - 34, height: 6),
        3,
        ArtPen.fill(
          (isLast ? accent : NightMatchColors.ink).withValues(
            alpha: 0.8 * shown,
          ),
        ),
      );
  }
}

double _flicker(double t, double delay) {
  final phase = shiftLoopTime(repeatLoopTime(t, 3), delay);
  return phase < 0.1
      ? 1
      : phase < 0.2
      ? 0.4
      : phase < 0.3
      ? 0.95
      : 0.3;
}

void _paintBolt(ArtPen pen, Offset at, Color accent, double alpha) {
  final points = [
    const Offset(0, 0),
    const Offset(-14, 30),
    const Offset(-2, 30),
    const Offset(-10, 54),
    const Offset(14, 18),
    const Offset(2, 18),
    const Offset(10, 0),
  ];
  pen.canvas.drawPath(
    Path()..addPolygon([for (final point in points) at + point], true),
    ArtPen.fill(accent.withValues(alpha: alpha)),
  );
}
