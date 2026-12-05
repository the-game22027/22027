import 'package:flutter/painting.dart';

import 'package:the_game/core/design/games/backdrop_brush.dart';
import 'package:the_game/core/design/night_match_colors.dart';

/// Backdrops drawn from boards and objects: BUZZ, MYSTERY, GRID, TRAP, ALL IN, VAULT.
extension BoardBackdrops on BackdropBrush {
  void paintBuzzer(Color accent) {
    final right = width / 2;
    canvas
      ..save()
      ..clipPath(
        Path()..addPolygon([
          Offset(width * 0.12, -105),
          Offset(right, -105),
          Offset(right, 105),
          Offset(width * 0.25, 105),
        ], true),
      );
    for (var y = -83.0; y < 105; y += 24) {
      canvas.drawRect(
        Rect.fromLTRB(-right, y, right, y + 2),
        BackdropBrush.fill(accent.withValues(alpha: 0.09)),
      );
    }
    canvas.restore();
  }

  /// A case file: lines of a typed page.
  void paintMystery() {
    final line = BackdropBrush.stroke(NightMatchColors.faintLine, 1);
    for (var y = -76.0; y <= 84; y += 20) {
      canvas.drawLine(Offset(-width * 0.38, y), Offset(width * 0.38, y), line);
    }
  }

  void paintGrid() {
    final line = BackdropBrush.stroke(NightMatchColors.line);
    for (final at in const [-31.0, 31.0]) {
      canvas
        ..drawLine(Offset(at, -93), Offset(at, 93), line)
        ..drawLine(Offset(-93, at), Offset(93, at), line);
    }
  }

  void paintTrap() => dashedLine(
    Offset(-width * 0.38, 26),
    Offset(width * 0.38, 26),
    BackdropBrush.stroke(NightMatchColors.wrong.withValues(alpha: 0.8)),
    9,
    6,
  );

  void paintAllIn(Color gold) {
    canvas
      ..drawCircle(
        Offset.zero,
        126,
        BackdropBrush.stroke(gold.withValues(alpha: 0.05), 22),
      )
      ..drawCircle(
        Offset.zero,
        115,
        BackdropBrush.stroke(gold.withValues(alpha: 0.18), 1),
      )
      ..drawCircle(
        Offset.zero,
        86,
        BackdropBrush.stroke(gold.withValues(alpha: 0.08), 1),
      );
  }

  /// The dial of a safe with its notches.
  void paintVault() {
    final green = NightMatchColors.right.withValues(alpha: 0.14);
    canvas
      ..drawCircle(Offset.zero, 92, BackdropBrush.stroke(green))
      ..drawCircle(Offset.zero, 76, BackdropBrush.stroke(green, 1));
    for (final notch in hexagon(92)) {
      canvas.drawLine(notch * 0.9, notch * 1.1, BackdropBrush.stroke(green, 3));
    }
  }
}
