import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/design/worlds/design_space.dart';
import 'package:the_game/core/design/worlds/world_layers.dart';
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_desk_stamp.dart';
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_world.dart';

/// Paints [ForgedLook]: a glow, faint pitch lines, the lamp, two tilted sheets, the pen with two
/// drops of ink, the lens, the scan band, the big stamp, a tint and the fade at the bottom
/// (artboard `ForgedDesk`). Still: worlds never move between changes.
class ForgedDeskPainter extends CustomPainter {
  ForgedDeskPainter(this.look, {required this.stampText});

  final ForgedLook look;
  final String stampText;

  static Color _alpha(Color color, double alpha) =>
      color.withValues(alpha: alpha.clamp(0, 1));

  @override
  void paint(Canvas canvas, Size size) {
    final space = DesignSpace(size);
    paintRadialGlow(
      canvas,
      space.rect(look.glowLeft, look.glowTop, 640, 640),
      colors: [
        _alpha(look.light, look.glow),
        _alpha(NightMatchColors.pitchNight, 0),
      ],
    );
    _paintPitchLines(canvas, space);
    paintRadialGlow(
      canvas,
      space.rect(30, -300, 600, 680),
      colors: [_alpha(look.light, look.lamp), _alpha(look.light, 0)],
    );
    _paintSheet(canvas, space, degrees: -5, fill: .45, withLines: false);
    _paintSheet(canvas, space, degrees: 3.5, fill: .55, withLines: true);
    _paintPenAndLens(canvas, space);
    if (look.scan > 0) {
      final band = space.rect(0, 300, 390, 140);
      canvas.drawRect(
        band,
        Paint()
          ..shader = ui.Gradient.linear(
            band.topCenter,
            band.bottomCenter,
            [
              _alpha(NightMatchColors.rival, 0),
              _alpha(NightMatchColors.rival, look.scan),
              _alpha(NightMatchColors.rival, 0),
            ],
            const [0, .5, 1],
          ),
      );
    }
    paintForgedStamp(
      canvas,
      space,
      text: stampText,
      color: _alpha(look.light, look.stamp),
    );
    if (look.tint > 0) {
      canvas.drawRect(
        Offset.zero & size,
        Paint()..color = _alpha(NightMatchColors.wrong, look.tint),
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
            _alpha(NightMatchColors.pitchNight, .97),
            _alpha(NightMatchColors.pitchNight, .97),
            _alpha(NightMatchColors.pitchNight, 0),
          ],
          const [0, .5, 1],
        ),
    );
  }

  void _paintPitchLines(Canvas canvas, DesignSpace space) {
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = space.length(1.4)
      ..color = _alpha(NightMatchColors.chalk, .05);
    canvas
      ..drawRect(space.rect(18, 96, 354, 700), line)
      ..drawLine(space.point(18, 446), space.point(372, 446), line)
      ..drawCircle(space.point(195, 446), space.length(64), line);
  }

  void _paintSheet(
    Canvas canvas,
    DesignSpace space, {
    required double degrees,
    required double fill,
    required bool withLines,
  }) {
    final pivot = space.point(195, 430);
    final sheet = RRect.fromRectAndRadius(
      space.rect(44, 196, 302, 470),
      Radius.circular(space.length(16)),
    );
    final edgeAlpha = look.lens > .3 || look.pen > .4 ? .16 : .08;
    canvas
      ..save()
      ..translate(pivot.dx, pivot.dy)
      ..rotate(degrees * math.pi / 180)
      ..translate(-pivot.dx, -pivot.dy)
      ..drawRRect(sheet, Paint()..color = _alpha(NightMatchColors.card, fill))
      ..drawRRect(
        sheet,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = space.length(1.2)
          ..color = _alpha(look.light, edgeAlpha),
      );
    if (withLines) {
      final line = Paint()
        ..strokeWidth = space.length(1)
        ..color = _alpha(NightMatchColors.chalk, .05);
      for (final (y, toX) in [
        (270.0, 320.0),
        (310.0, 290.0),
        (350.0, 306.0),
        (390.0, 270.0),
      ]) {
        canvas.drawLine(space.point(70, y), space.point(toX, y), line);
      }
    }
    canvas.restore();
  }

  void _paintPenAndLens(Canvas canvas, DesignSpace space) {
    final pen = _alpha(NightMatchColors.accent, look.pen);
    final ink = Paint()..color = _alpha(NightMatchColors.accent, look.pen * .8);
    canvas
      ..drawLine(
        space.point(372, 604),
        space.point(292, 700),
        Paint()
          ..color = pen
          ..strokeCap = StrokeCap.round
          ..strokeWidth = space.length(2.2),
      )
      ..drawPath(
        Path()
          ..moveTo(space.x(292), space.y(700))
          ..lineTo(space.x(283), space.y(716))
          ..lineTo(space.x(299), space.y(706))
          ..close(),
        Paint()..color = pen,
      )
      ..drawCircle(space.point(280, 724), space.length(3), ink)
      ..drawCircle(space.point(266, 732), space.length(2), ink);
    final lens = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = space.length(2.4)
      ..color = _alpha(NightMatchColors.rival, look.lens);
    canvas
      ..drawCircle(space.point(96, 636), space.length(54), lens)
      ..drawLine(
        space.point(58, 676),
        space.point(26, 712),
        lens..strokeWidth = space.length(7),
      );
  }

  @override
  bool shouldRepaint(ForgedDeskPainter oldDelegate) =>
      oldDelegate.look != look || oldDelegate.stampText != stampText;
}
