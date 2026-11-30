import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/design/worlds/design_space.dart';
import 'package:the_game/core/design/worlds/world_layers.dart';
import 'package:the_game/features/battles/games/radar/presentation/widgets/radar_world.dart';

/// Paints [RadarLook]: a glow, the sweep, five rings with a cross and two dashed diagonals, five
/// blips, an optional red tint and the fade at the bottom (artboard `RadarWorld`).
class RadarPainter extends CustomPainter {
  RadarPainter(this.look);

  final RadarLook look;

  /// Left, top and size of each blip on the artboard.
  static const _blips = [
    (96.0, 262.0, 6.0),
    (292.0, 318.0, 5.0),
    (250.0, 520.0, 7.0),
    (120.0, 590.0, 5.0),
    (330.0, 470.0, 4.0),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final space = DesignSpace(size);
    final center = space.point(195, 400);
    paintRadialGlow(
      canvas,
      space.rect(-165, 40, 720, 720),
      colors: [
        look.light.withValues(alpha: look.glow),
        NightMatchColors.pitchNight.withValues(alpha: 0),
      ],
    );
    _paintSweep(canvas, center, space.length(360));
    _paintRingsAndLines(canvas, space, center);
    _paintBlips(canvas, space);
    if (look.tint > 0) {
      canvas.drawRect(
        Offset.zero & size,
        Paint()..color = NightMatchColors.wrong.withValues(alpha: look.tint),
      );
    }
    final fade = space.rect(0, 544, 390, 300);
    canvas.drawRect(
      fade,
      Paint()
        ..shader = ui.Gradient.linear(
          fade.bottomCenter,
          fade.topCenter,
          [
            NightMatchColors.pitchNight.withValues(alpha: 0.97),
            NightMatchColors.pitchNight.withValues(alpha: 0.97),
            NightMatchColors.pitchNight.withValues(alpha: 0),
          ],
          const [0, 0.5, 1],
        ),
    );
  }

  /// CSS `conic-gradient(from 300deg, sweep, transparent 62deg, transparent 360deg)`: CSS counts
  /// angles from the top, Flutter from the right, so the start is 300° − 90°.
  void _paintSweep(Canvas canvas, Offset center, double radius) {
    final start = (300 - 90) * math.pi / 180;
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = ui.Gradient.sweep(
          center,
          [
            look.light.withValues(alpha: look.sweep),
            look.light.withValues(alpha: 0),
            look.light.withValues(alpha: 0),
          ],
          const [0, 62 / 360, 1],
          TileMode.clamp,
          start,
          start + 2 * math.pi,
        ),
    );
  }

  void _paintRingsAndLines(Canvas canvas, DesignSpace space, Offset center) {
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = space.length(1.4)
      ..color = look.light.withValues(alpha: look.lines);
    for (final radius in [70.0, 140.0, 210.0, 280.0, 350.0]) {
      canvas.drawCircle(center, space.length(radius), line);
    }
    canvas
      ..drawLine(space.point(-20, 400), space.point(410, 400), line)
      ..drawLine(space.point(195, 20), space.point(195, 780), line);
    final dashed = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = space.length(1)
      ..color = look.light.withValues(alpha: look.lines);
    for (final (from, to) in [
      (space.point(40, 245), space.point(350, 555)),
      (space.point(350, 245), space.point(40, 555)),
    ]) {
      _paintDashedLine(
        canvas,
        from,
        to,
        dashed,
        space.length(3),
        space.length(9),
      );
    }
  }

  void _paintDashedLine(
    Canvas canvas,
    Offset from,
    Offset to,
    Paint paint,
    double dash,
    double gap,
  ) {
    final length = (to - from).distance;
    final direction = (to - from) / length;
    for (var at = 0.0; at < length; at += dash + gap) {
      final end = math.min(at + dash, length);
      canvas.drawLine(from + direction * at, from + direction * end, paint);
    }
  }

  void _paintBlips(Canvas canvas, DesignSpace space) {
    final dot = Paint()..color = look.light.withValues(alpha: look.blip);
    final halo = Paint()..color = look.light.withValues(alpha: 0.08);
    for (final (left, top, blipSize) in _blips) {
      final at = space.point(left + blipSize / 2, top + blipSize / 2);
      final radius = space.length(blipSize / 2);
      canvas
        ..drawCircle(at, radius + space.length(4), halo)
        ..drawCircle(at, radius, dot);
    }
  }

  @override
  bool shouldRepaint(RadarPainter oldDelegate) => oldDelegate.look != look;
}
