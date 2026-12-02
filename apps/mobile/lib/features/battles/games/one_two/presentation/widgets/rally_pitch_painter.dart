import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/design/worlds/design_space.dart';
import 'package:the_game/core/design/worlds/world_layers.dart';
import 'package:the_game/features/battles/games/one_two/presentation/widgets/rally_pitch_world.dart';

/// Paints [RallyLook]: a glow, the pitch lines, the rally's zigzag, the lane between the two
/// spots, the ball, an optional red tint and the fade at the bottom (`RallyPitch`).
class RallyPitchPainter extends CustomPainter {
  RallyPitchPainter(this.look);

  final RallyLook look;

  static const _meSpot = Offset(300, 520);
  static const _rivalSpot = Offset(90, 520);

  @override
  void paint(Canvas canvas, Size size) {
    final space = DesignSpace(size);
    paintRadialGlow(
      canvas,
      space.rect(-150, 140, 690, 620),
      colors: [
        look.accent.withValues(alpha: look.glow),
        NightMatchColors.pitchNight.withValues(alpha: 0),
      ],
    );
    _paintPitchLines(canvas, space);
    _paintTrail(canvas, space);
    final lane = Path()
      ..moveTo(space.x(300), space.y(520))
      ..cubicTo(
        space.x(250),
        space.y(470),
        space.x(140),
        space.y(470),
        space.x(90),
        space.y(520),
      );
    _drawDashed(
      canvas,
      lane,
      _stroke(space, 2.4, look.accent.withValues(alpha: look.lane)),
      on: space.length(look.isLaneDotted ? 2 : 8),
      off: space.length(look.isLaneDotted ? 6 : 8),
    );
    _paintSpot(canvas, space, _meSpot, NightMatchColors.accent, look.meLit);
    _paintSpot(
      canvas,
      space,
      _rivalSpot,
      NightMatchColors.rival,
      look.rivalLit,
    );
    _paintBall(canvas, space);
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

  Paint _stroke(DesignSpace space, double width, Color color) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeWidth = space.length(width)
    ..color = color;

  void _paintPitchLines(Canvas canvas, DesignSpace space) {
    final lines = _stroke(
      space,
      1.4,
      NightMatchColors.chalk.withValues(alpha: 0.07),
    );
    canvas
      ..drawRect(space.rect(18, 96, 354, 700), lines)
      ..drawLine(space.point(18, 446), space.point(372, 446), lines)
      ..drawCircle(space.point(195, 446), space.length(64), lines)
      ..drawRect(space.rect(100, 96, 190, 96), lines)
      ..drawRect(space.rect(100, 700, 190, 96), lines);
  }

  /// One leg per return, oldest at the top, fading as it goes up.
  void _paintTrail(Canvas canvas, DesignSpace space) {
    final points = [
      for (var index = 0; index < look.passes; index++)
        space.point(index.isEven ? 268 : 112, 410 - index * 46.0),
    ];
    if (points.length > 1) {
      _drawDashed(
        canvas,
        Path()..addPolygon(points, false),
        _stroke(space, 1.6, look.accent.withValues(alpha: 0.30)),
        on: space.length(3),
        off: space.length(7),
      );
    }
    for (final (index, point) in points.indexed) {
      canvas.drawCircle(
        point,
        space.length(5),
        Paint()..color = look.accent.withValues(alpha: 0.55 - index * 0.07),
      );
    }
  }

  void _paintSpot(
    Canvas canvas,
    DesignSpace space,
    Offset spot,
    Color color,
    double lit,
  ) {
    final center = space.point(spot.dx, spot.dy);
    final halo = 0.03 + (0.14 - 0.03) * lit;
    final edge = 0.35 + (0.95 - 0.35) * lit;
    canvas
      ..drawCircle(
        center,
        space.length(19),
        Paint()..color = color.withValues(alpha: halo),
      )
      ..drawCircle(
        center,
        space.length(12),
        Paint()..color = NightMatchColors.card,
      );
    paintRing(
      canvas,
      center,
      outerRadius: space.length(12),
      strokeWidth: space.length(3),
      color: color.withValues(alpha: edge),
    );
  }

  void _paintBall(Canvas canvas, DesignSpace space) {
    final center = space.point(look.ball.dx, look.ball.dy);
    final radius = space.length(10);
    canvas
      ..drawCircle(
        center,
        radius,
        Paint()
          ..color = look.accent.withValues(alpha: 0.45)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 11),
      )
      ..drawCircle(center, radius, Paint()..color = NightMatchColors.ink);
    paintRing(
      canvas,
      center,
      outerRadius: radius,
      strokeWidth: space.length(3),
      color: look.accent.withValues(alpha: 0.9),
    );
  }

  /// SVG `stroke-dasharray="on off"` along [path].
  void _drawDashed(
    Canvas canvas,
    Path path,
    Paint paint, {
    required double on,
    required double off,
  }) {
    for (final metric in path.computeMetrics()) {
      for (var start = 0.0; start < metric.length; start += on + off) {
        canvas.drawPath(metric.extractPath(start, start + on), paint);
      }
    }
  }

  @override
  bool shouldRepaint(RallyPitchPainter oldDelegate) => oldDelegate.look != look;
}
