import 'dart:math' as math;
import 'dart:ui';
import 'package:the_game/core/design/games/art/art_pen.dart';
import 'package:the_game/core/design/night_match_colors.dart';

/// ALL IN (game auction): the gavel comes down, chips stacked, the bid number pops.
void paintAuctionScene(ArtPen pen, double t, Color accent) {
  final canvas = pen.canvas;
  final rim = ArtPen.stroke(
    Color.lerp(accent, NightMatchColors.pitchNight, 0.6)!,
    1.5,
  );
  for (final (x, layers, color) in [
    (110.0, 4, accent),
    (160.0, 2, NightMatchColors.wrong),
  ]) {
    for (var layer = 0; layer < layers; layer++) {
      final chip = Rect.fromCenter(
        center: Offset(x, 150 - layer * 8.0),
        width: 52,
        height: 16,
      );
      canvas
        ..drawOval(chip, ArtPen.fill(color))
        ..drawOval(chip, rim);
    }
  }
  pen
    ..roundRect(
      const Rect.fromLTWH(226, 146, 96, 16),
      4,
      ArtPen.fill(Color.lerp(accent, NightMatchColors.pitchNight, 0.75)!),
    )
    ..roundRect(
      const Rect.fromLTWH(226, 146, 96, 16),
      4,
      ArtPen.stroke(accent, 1.5),
    );
  final beat = repeatLoopTime(t, 2);
  final degrees = beat < 0.4
      ? -28.0
      : beat < 0.55
      ? -28 + 32 * easeBetween(beat, 0.4, 0.55)
      : beat < 0.62
      ? 4 - 4 * easeBetween(beat, 0.55, 0.62)
      : beat < 0.8
      ? -28 * easeBetween(beat, 0.62, 0.8)
      : -28.0;
  canvas
    ..save()
    ..translate(330, 150)
    ..rotate(degrees * math.pi / 180)
    ..translate(-330, -150);
  pen
    ..turnedRect(
      const Rect.fromLTWH(236, 68, 18, 96),
      4,
      -60,
      ArtPen.fill(Color.lerp(accent, NightMatchColors.pitchNight, 0.45)!),
    )
    ..roundRect(const Rect.fromLTWH(236, 104, 48, 26), 6, ArtPen.fill(accent))
    ..roundRect(const Rect.fromLTWH(236, 104, 48, 26), 6, rim);
  canvas.restore();
  final shown = clueOpacityAt(beat);
  pen
    ..text(
      '7',
      const Offset(135, 76),
      size: 34,
      color: accent.withValues(alpha: shown),
    )
    ..roundRect(
      Rect.fromCenter(center: const Offset(135, 100), width: 36, height: 6),
      3,
      ArtPen.fill(NightMatchColors.muted.withValues(alpha: 0.7 * shown)),
    );
}
