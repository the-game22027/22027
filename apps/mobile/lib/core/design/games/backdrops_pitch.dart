import 'dart:math' as math;

import 'package:flutter/painting.dart';

import 'package:the_game/core/design/games/backdrop_brush.dart';
import 'package:the_game/core/design/night_match_colors.dart';

/// Backdrops drawn from moves on the pitch: HEX, FAKE XI, ONE-TWO, THREAD, SUS, PRESS.
extension PitchBackdrops on BackdropBrush {
  void paintHex(Color tint) {
    polygon(hexagon(86), BackdropBrush.fill(tint.withValues(alpha: 0.07)));
    polygon(hexagon(86), BackdropBrush.stroke(tint.withValues(alpha: 0.22), 1));
    canvas.drawLine(
      Offset.fromDirection(-math.pi / 6, 130),
      Offset.fromDirection(math.pi * 5 / 6, 130),
      BackdropBrush.stroke(tint.withValues(alpha: 0.22), 4),
    );
  }

  /// The one name that does not belong, struck through.
  void paintFakeXi() => canvas.drawLine(
    const Offset(-75, 12),
    const Offset(75, -20),
    BackdropBrush.stroke(NightMatchColors.wrong.withValues(alpha: 0.75), 4),
  );

  void paintOneTwo(Color tint) {
    final pass = Path()
      ..moveTo(-90, -38)
      ..quadraticBezierTo(0, -108, 90, -38);
    final paint = BackdropBrush.stroke(tint.withValues(alpha: 0.6));
    for (final metric in pass.computeMetrics()) {
      for (var at = 0.0; at < metric.length; at += 14) {
        canvas.drawPath(metric.extractPath(at, at + 8), paint);
      }
    }
    for (final end in const [Offset(-90, -38), Offset(90, -38)]) {
      canvas.drawCircle(end, 5, BackdropBrush.fill(tint));
    }
  }

  void paintThread(Color tint) {
    final reach = width * 0.42;
    dashedLine(
      Offset(-reach, 0),
      Offset(reach, 0),
      BackdropBrush.stroke(tint.withValues(alpha: 0.4)),
      26,
      8,
    );
    for (var knot = -2; knot <= 2; knot++) {
      canvas.drawCircle(
        Offset(reach / 2 * knot, 0),
        4,
        BackdropBrush.fill(tint.withValues(alpha: 0.75)),
      );
    }
  }

  /// Four seats, one of them the odd one.
  void paintSus() {
    for (var seat = 0; seat < 4; seat++) {
      canvas.drawCircle(
        Offset(-60 + seat * 40, -66),
        7,
        BackdropBrush.fill(
          seat == 0
              ? NightMatchColors.wrong
              : NightMatchColors.ink.withValues(alpha: 0.7),
        ),
      );
    }
  }

  /// Cards piling up from below.
  void paintPress() {
    for (var card = 0; card < 3; card++) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            -90.0 + card * 12,
            52.0 + card * 16,
            180 - card * 24,
            10,
          ),
          const Radius.circular(4),
        ),
        BackdropBrush.fill(
          NightMatchColors.wrong.withValues(alpha: 0.28 - card * 0.08),
        ),
      );
    }
  }
}
