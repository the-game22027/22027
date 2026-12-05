import 'dart:math' as math;
import 'package:flutter/painting.dart';
import 'package:the_game/core/design/games/art/art_pen.dart';
import 'package:the_game/core/design/night_match_colors.dart';

/// IMPOSTER (game imposter): a row of shirts under a sweeping spotlight; one glows with a "?".
void paintImposterScene(ArtPen pen, double t, Color accent) {
  final canvas = pen.canvas;
  final swing = (-24 + 48 * breathe(t)) * math.pi / 180;
  canvas
    ..save()
    ..translate(195, -10)
    ..rotate(swing)
    ..drawPath(
      Path()..addPolygon(const [
        Offset(-12, 0),
        Offset(12, 0),
        Offset(55, 200),
        Offset(-55, 200),
      ], true),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [accent.withValues(alpha: 0.45), accent.withValues(alpha: 0)],
        ).createShader(const Rect.fromLTWH(-55, 0, 110, 200)),
    )
    ..restore()
    ..drawOval(
      Rect.fromCenter(center: const Offset(195, 170), width: 300, height: 28),
      ArtPen.fill(NightMatchColors.chalk.withValues(alpha: 0.05)),
    );
  const others = [
    (Offset(74, 123), 52.0, 0.0, '7'),
    (Offset(129, 119), 60.0, 0.12, '10'),
    (Offset(261, 119), 60.0, 0.34, '9'),
    (Offset(316, 123), 52.0, 0.0, '4'),
  ];
  for (final (center, size, delay, number) in others) {
    final lift = delay == 0
        ? 0.0
        : -4 * breathe(shiftLoopTime(repeatLoopTime(t, 2), delay));
    final shirt = ArtPen.shirt(center + Offset(0, lift), size);
    canvas
      ..drawPath(shirt, ArtPen.fill(NightMatchColors.track))
      ..drawPath(shirt, ArtPen.stroke(NightMatchColors.line, 1.5));
    pen.text(
      number,
      center + Offset(0, 6 + lift),
      size: 16,
      color: NightMatchColors.muted,
    );
  }
  pen.glowCircle(const Offset(195, 114), 54, accent, 0.35 + 0.55 * breathe(t));
  final lift = -4 * breathe(repeatLoopTime(t, 2));
  final shirt = ArtPen.shirt(Offset(195, 113 + lift), 74);
  canvas
    ..drawPath(
      shirt,
      ArtPen.fill(Color.lerp(accent, NightMatchColors.pitchNight, 0.7)!),
    )
    ..drawPath(shirt, ArtPen.stroke(accent, 1.5));
  pen.text(
    '?',
    Offset(195, 116 + lift),
    size: 30,
    color: Color.lerp(accent, NightMatchColors.ink, 0.7)!,
    family: 'Lalezar',
    weight: FontWeight.w400,
  );
}
