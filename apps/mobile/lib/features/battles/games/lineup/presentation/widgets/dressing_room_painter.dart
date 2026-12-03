import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/design/worlds/design_space.dart';
import 'package:the_game/core/design/worlds/world_layers.dart';
import 'package:the_game/features/battles/games/lineup/presentation/widgets/dressing_room_world.dart';

/// Builds the jersey silhouette shared by `DressingRoom.dc.html` and the pitch slots.
Path buildJerseyPath(Offset center, double scale) {
  Offset pt(double dx, double dy) =>
      Offset(center.dx + dx * scale, center.dy + dy * scale);
  return Path()
    ..moveTo(pt(-9, -24).dx, pt(-9, -24).dy)
    ..quadraticBezierTo(
      pt(0, -17).dx,
      pt(0, -17).dy,
      pt(9, -24).dx,
      pt(9, -24).dy,
    )
    ..lineTo(pt(22, -16).dx, pt(22, -16).dy)
    ..lineTo(pt(18, -4).dx, pt(18, -4).dy)
    ..lineTo(pt(12, -7).dx, pt(12, -7).dy)
    ..lineTo(pt(12, 24).dx, pt(12, 24).dy)
    ..lineTo(pt(-12, 24).dx, pt(-12, 24).dy)
    ..lineTo(pt(-12, -7).dx, pt(-12, -7).dy)
    ..lineTo(pt(-18, -4).dx, pt(-18, -4).dy)
    ..lineTo(pt(-22, -16).dx, pt(-22, -16).dy)
    ..close();
}

/// Paints the two locker rows, benches, 11 hanging shirts and floor fade (`DressingRoom.dc.html`).
class DressingRoomPainter extends CustomPainter {
  DressingRoomPainter(this.look);

  final DressingRoomLook look;

  @override
  void paint(Canvas canvas, Size size) {
    final space = DesignSpace(size);
    paintRadialGlow(
      canvas,
      space.rect(-185, -120, 760, 640),
      colors: [
        look.glowColor,
        NightMatchColors.pitchNight.withValues(alpha: 0),
      ],
    );
    _paintBaysAndBenches(canvas, size, space);
    _paintShirts(canvas, space);
    if (look.tintColor.a > 0) {
      canvas.drawRect(Offset.zero & size, Paint()..color = look.tintColor);
    }
    final bottomRect = Rect.fromLTRB(
      0,
      size.height - space.y(300),
      size.width,
      size.height,
    );
    canvas.drawRect(
      bottomRect,
      Paint()
        ..shader = ui.Gradient.linear(
          bottomRect.bottomCenter,
          bottomRect.topCenter,
          [
            NightMatchColors.pitchNight.withValues(alpha: 0.97),
            NightMatchColors.pitchNight.withValues(alpha: 0.97),
            NightMatchColors.pitchNight.withValues(alpha: 0),
          ],
          const [0, 0.5, 1],
        ),
    );
  }

  void _paintBaysAndBenches(Canvas canvas, Size size, DesignSpace space) {
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = space.length(1.4)
      ..strokeCap = StrokeCap.round
      ..color = look.linesColor;
    canvas.drawLine(
      Offset(0, space.y(150)),
      Offset(size.width, space.y(150)),
      stroke,
    );
    for (final x in const [65.0, 130.0, 195.0, 260.0, 325.0]) {
      canvas.drawLine(space.point(x, 150), space.point(x, 330), stroke);
    }
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        space.rect(8, 330, 374, 14),
        Radius.circular(space.length(4)),
      ),
      stroke,
    );
    canvas.drawLine(
      Offset(0, space.y(420)),
      Offset(size.width, space.y(420)),
      stroke,
    );
    for (final x in const [78.0, 156.0, 234.0, 312.0]) {
      canvas.drawLine(space.point(x, 420), space.point(x, 600), stroke);
    }
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        space.rect(8, 600, 374, 14),
        Radius.circular(space.length(4)),
      ),
      stroke,
    );
    canvas
      ..drawLine(space.point(60, 760), space.point(330, 760), stroke)
      ..drawLine(space.point(80, 760), space.point(80, 790), stroke)
      ..drawLine(space.point(310, 760), space.point(310, 790), stroke);
  }

  void _paintShirts(Canvas canvas, DesignSpace space) {
    final spots = <Offset>[
      for (var index = 0; index < 6; index++) Offset(32.5 + 65 * index, 196),
      for (var index = 0; index < 5; index++) Offset(39.0 + 78 * index, 466),
    ];
    final mine = look.mineCount.round();
    final rival = look.rivalCount.round();
    final pegPaint = Paint()
      ..color = NightMatchColors.chalk.withValues(alpha: 0.16);
    for (var index = 0; index < spots.length; index++) {
      final spot = spots[index];
      final ownerColor = index < mine
          ? NightMatchColors.accent
          : index < mine + rival
          ? NightMatchColors.rival
          : null;
      canvas.drawCircle(
        space.point(spot.dx, spot.dy + 4),
        space.length(4),
        pegPaint,
      );
      final shirtCenter = space.point(spot.dx, spot.dy + 40);
      final path = buildJerseyPath(shirtCenter, space.widthScale);
      if (ownerColor != null) {
        canvas.drawPath(
          path,
          Paint()
            ..color = ownerColor.withValues(alpha: 0.45)
            ..maskFilter = MaskFilter.blur(BlurStyle.normal, space.length(6)),
        );
      }
      canvas
        ..drawPath(
          path,
          Paint()
            ..color = ownerColor != null
                ? ownerColor.withValues(alpha: 0.80)
                : NightMatchColors.chalk.withValues(alpha: 0.04),
        )
        ..drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = space.length(1.5)
            ..strokeJoin = StrokeJoin.round
            ..color =
                ownerColor ?? NightMatchColors.chalk.withValues(alpha: 0.16),
        );
    }
  }

  @override
  bool shouldRepaint(DressingRoomPainter oldDelegate) =>
      oldDelegate.look != look;
}
