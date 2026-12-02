import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/design/worlds/design_space.dart';
import 'package:the_game/core/design/worlds/world_layers.dart';
import 'package:the_game/features/battles/games/hex/presentation/widgets/hex_field_look.dart';

/// Paints [HexFieldLook]: the glows by each side's goals, the pitch lines, a mesh of 16 hexes,
/// your attack and the rival's, the "شيلها" rings, a tint and the fade at the bottom.
class HexFieldPainter extends CustomPainter {
  HexFieldPainter(this.look);

  final HexFieldLook look;

  /// Mesh hex centres (artboard coordinates): four rows of four, odd rows shifted left.
  static final _meshCenters = [
    for (var row = 0; row < 4; row++)
      for (var column = 0; column < 4; column++)
        Offset((row.isEven ? 95 : 55) + column * 80.0, 196 + row * 69.0),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final space = DesignSpace(size);
    void glow(Rect area, Color color) => paintRadialGlow(
      canvas,
      area,
      colors: [color, NightMatchColors.pitchNight.withValues(alpha: 0)],
    );
    glow(space.rect(-140, 110, 670, 580), look.mainGlow);
    glow(space.rect(-90, 200, 220, 340), look.westEastGlow);
    glow(space.rect(260, 200, 220, 340), look.westEastGlow);
    glow(space.rect(65, 50, 260, 180), look.northSouthGlow);
    final lines = _stroke(
      space,
      1.2,
      NightMatchColors.chalk.withValues(alpha: 0.055),
    );
    canvas
      ..drawRect(space.rect(16, 92, 358, 700), lines)
      ..drawLine(space.point(195, 92), space.point(195, 792), lines)
      ..drawCircle(space.point(195, 442), space.length(56), lines)
      ..drawRect(space.rect(16, 292, 52, 300), lines)
      ..drawRect(space.rect(322, 292, 52, 300), lines);
    final mesh = _stroke(space, 1, look.mesh);
    for (final center in _meshCenters) {
      canvas.drawPath(_hexagon(space, center), mesh);
    }
    paintDashedPath(
      canvas,
      _polyline(space, const [
        (22, 330),
        (95, 330),
        (135, 265),
        (215, 265),
        (255, 330),
        (368, 330),
      ]),
      _stroke(space, 2.2, look.attack),
      on: space.length(look.dash),
      off: space.length(look.gap),
    );
    paintDashedPath(
      canvas,
      _polyline(space, const [
        (195, 102),
        (195, 196),
        (175, 265),
        (215, 334),
        (195, 456),
      ]),
      _stroke(space, 2, look.rivalAttack),
      on: space.length(5),
      off: space.length(9),
    );
    if (look.hasClearRing) {
      final center = space.point(195, 316);
      for (final (radius, alpha, width, on, off) in const [
        (78.0, 0.42, 1.6, 6.0, 6.0),
        (108.0, 0.18, 1.2, 3.0, 9.0),
      ]) {
        paintDashedPath(
          canvas,
          Path()..addOval(
            Rect.fromCircle(center: center, radius: space.length(radius)),
          ),
          _stroke(
            space,
            width,
            NightMatchColors.accent.withValues(alpha: alpha),
          ),
          on: space.length(on),
          off: space.length(off),
        );
      }
    }
    final tint = look.tint;
    if (tint != null && tint.a > 0) {
      canvas.drawRect(Offset.zero & size, Paint()..color = tint);
    }
    final fade = space.rect(0, 554, 390, 290);
    canvas.drawRect(
      fade,
      Paint()
        ..shader = ui.Gradient.linear(
          fade.bottomCenter,
          fade.topCenter,
          [
            NightMatchColors.pitchNight.withValues(alpha: 0.98),
            NightMatchColors.pitchNight.withValues(alpha: 0.98),
            NightMatchColors.pitchNight.withValues(alpha: 0),
          ],
          const [0, 0.46, 1],
        ),
    );
  }

  Paint _stroke(DesignSpace space, double width, Color color) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = space.length(width)
    ..color = color;

  Path _hexagon(DesignSpace space, Offset c) => _polyline(space, [
    (c.dx, c.dy - 46),
    (c.dx + 40, c.dy - 23),
    (c.dx + 40, c.dy + 23),
    (c.dx, c.dy + 46),
    (c.dx - 40, c.dy + 23),
    (c.dx - 40, c.dy - 23),
  ])..close();

  Path _polyline(DesignSpace space, List<(double, double)> points) =>
      Path()
        ..addPolygon([for (final (x, y) in points) space.point(x, y)], false);

  @override
  bool shouldRepaint(HexFieldPainter oldDelegate) => oldDelegate.look != look;
}
