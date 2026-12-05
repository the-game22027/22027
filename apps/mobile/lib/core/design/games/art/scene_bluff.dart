import 'dart:math' as math;
import 'package:flutter/painting.dart';
import 'package:the_game/core/design/games/art/art_pen.dart';
import 'package:the_game/core/design/night_match_colors.dart';

/// BLUFF (game bluff): a real match card on the desk, the lens scanning it, the FAKE stamp landing.
void paintBluffScene(ArtPen pen, double t, Color accent) {
  final canvas = pen.canvas;
  pen.glowCircle(const Offset(195, 60), 230, accent, 0.22);
  pen
    ..turnedRect(
      const Rect.fromLTWH(40, 44, 70, 96),
      8,
      8,
      ArtPen.fill(NightMatchColors.card),
    )
    ..turnedRect(
      const Rect.fromLTWH(282, 50, 70, 96),
      8,
      -10,
      ArtPen.fill(NightMatchColors.card),
    );
  final stampIn = easeBetween(t, 0.55, 0.62);
  final jolt = t > 0.58 && t < 0.7
      ? math.sin((t - 0.58) / 0.12 * math.pi * 2) * 1.5
      : 0.0;
  canvas
    ..save()
    ..translate(195, 104)
    ..rotate((-4 + jolt) * math.pi / 180)
    ..translate(-195, -104);
  const card = Rect.fromLTWH(118, 22, 154, 164);
  pen
    ..roundRect(card, 12, ArtPen.fill(NightMatchColors.raised))
    ..roundRect(card, 12, ArtPen.stroke(NightMatchColors.line, 1.5))
    ..roundRect(
      const Rect.fromLTWH(118, 22, 154, 30),
      12,
      ArtPen.fill(NightMatchColors.raisedHigh),
    )
    ..text(
      '2 - 1',
      const Offset(195, 37),
      size: 15,
      color: NightMatchColors.ink,
    );
  const minutes = ["34'", "71'", "88'"];
  const widths = [80.0, 64.0, 86.0];
  for (var row = 0; row < 3; row++) {
    final y = 64.0 + row * 26;
    pen.text(
      minutes[row],
      Offset(244, y + 7),
      size: 11,
      color: NightMatchColors.muted,
      weight: FontWeight.w600,
    );
    final pill = Rect.fromLTWH(136, y, widths[row], 14);
    final isFake = row == 2;
    pen.roundRect(
      pill,
      7,
      ArtPen.fill(
        isFake ? accent.withValues(alpha: 0.35) : NightMatchColors.track,
      ),
    );
    if (isFake) pen.roundRect(pill, 7, ArtPen.stroke(accent, 1));
  }
  for (final chip in const [
    Rect.fromLTWH(136, 148, 40, 12),
    Rect.fromLTWH(182, 148, 40, 12),
    Rect.fromLTWH(228, 148, 28, 12),
    Rect.fromLTWH(136, 166, 52, 12),
    Rect.fromLTWH(194, 166, 38, 12),
  ]) {
    pen.roundRect(chip, 6, ArtPen.fill(NightMatchColors.track));
  }
  final stampAlpha = t < 0.55
      ? 0.0
      : t < 0.92
      ? 1.0
      : 1 - (t - 0.92) / 0.08;
  if (stampAlpha > 0) {
    final grow = 1.9 - 0.9 * stampIn;
    canvas
      ..save()
      ..translate(195, 123)
      ..rotate(-14 * math.pi / 180)
      ..scale(grow);
    pen
      ..roundRect(
        const Rect.fromLTWH(-49, -19, 98, 38),
        6,
        ArtPen.stroke(accent.withValues(alpha: stampAlpha), 3.5),
      )
      ..text(
        'FAKE',
        Offset.zero,
        size: 24,
        color: accent.withValues(alpha: stampAlpha),
        family: 'BlackOpsOne',
        weight: FontWeight.w400,
      );
    canvas.restore();
  }
  canvas.restore();
  final lens = _lensOffsetAt(t);
  canvas
    ..drawCircle(
      const Offset(152, 74) + lens,
      22,
      ArtPen.fill(NightMatchColors.chalk.withValues(alpha: 0.10)),
    )
    ..drawCircle(
      const Offset(152, 74) + lens,
      22,
      ArtPen.stroke(NightMatchColors.chalk, 4),
    )
    ..drawLine(
      const Offset(136, 91) + lens,
      const Offset(116, 112) + lens,
      ArtPen.stroke(NightMatchColors.chalk, 8),
    );
}

Offset _lensOffsetAt(double t) {
  const stops = [
    Offset.zero,
    Offset(70, 26),
    Offset(10, 52),
    Offset(64, 74),
    Offset.zero,
  ];
  final scaled = t * 4;
  final leg = scaled.floor().clamp(0, 3);
  return Offset.lerp(
    stops[leg],
    stops[leg + 1],
    easeBetween(scaled - leg, 0, 1),
  )!;
}
