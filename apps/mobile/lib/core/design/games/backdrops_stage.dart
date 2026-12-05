import 'package:flutter/painting.dart';

import 'package:the_game/core/design/games/backdrop_brush.dart';
import 'package:the_game/core/design/night_match_colors.dart';

/// Backdrops drawn from light and shapes: RADAR, SOLO, BRIDGE, UNDERCOVER, SIEGE.
extension StageBackdrops on BackdropBrush {
  void paintRadar(Color tint) {
    polygon(const [
      Offset(-16, -105),
      Offset(16, -105),
      Offset(130, 105),
      Offset(-130, 105),
    ], BackdropBrush.fill(NightMatchColors.floodlight.withValues(alpha: 0.05)));
    for (final radius in const [48.0, 84.0]) {
      canvas.drawCircle(
        Offset.zero,
        radius,
        BackdropBrush.stroke(tint.withValues(alpha: 0.16), 1),
      );
    }
  }

  /// One pool of light on the floor.
  void paintSolo(Color tint) {
    const pool = Rect.fromLTRB(-140, -20, 140, 100);
    canvas.drawOval(
      pool,
      Paint()
        ..shader = RadialGradient(
          colors: [tint.withValues(alpha: 0.24), tint.withValues(alpha: 0)],
        ).createShader(pool),
    );
  }

  void paintBridge(Color tint) {
    final arch = Path()
      ..moveTo(-115, 55)
      ..cubicTo(-115, -100, 115, -100, 115, 55);
    canvas.drawPath(arch, BackdropBrush.stroke(tint.withValues(alpha: 0.4), 3));
  }

  void paintUndercover(Color tint) {
    const card = Size(150, 190);
    turnedCard(card, -0.105, BackdropBrush.fill(tint.withValues(alpha: 0.05)));
    turnedCard(
      card,
      -0.105,
      BackdropBrush.stroke(tint.withValues(alpha: 0.45)),
    );
    turnedCard(card, 0.122, BackdropBrush.stroke(NightMatchColors.line, 1));
  }

  /// Walls closing in on a keep.
  void paintSiege(Color tint) {
    for (var wall = 0; wall < 3; wall++) {
      turnedCard(
        Size(250.0 - wall * 60, 180.0 - wall * 44),
        0,
        BackdropBrush.stroke(tint.withValues(alpha: 0.1 + wall * 0.06)),
      );
    }
  }
}
