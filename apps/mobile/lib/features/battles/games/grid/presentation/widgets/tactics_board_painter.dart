import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/design/worlds/design_space.dart';
import 'package:the_game/core/design/worlds/world_layers.dart';
import 'package:the_game/features/battles/games/grid/presentation/widgets/tactics_board_world.dart';

/// Paints the chalk tactical marks, curved arrows, penalty box and player tokens (`TacticsBoard.dc.html`).
class TacticsBoardPainter extends CustomPainter {
  TacticsBoardPainter(this.look);

  final TacticsBoardLook look;

  @override
  void paint(Canvas canvas, Size size) {
    final space = DesignSpace(size);
    paintRadialGlow(
      canvas,
      space.rect(-60, 80, 320, 260),
      colors: [
        NightMatchColors.chalk.withValues(alpha: 0.035),
        NightMatchColors.chalk.withValues(alpha: 0),
      ],
    );
    paintRadialGlow(
      canvas,
      space.rect(110, 520, 360, 280),
      colors: [
        NightMatchColors.chalk.withValues(alpha: 0.03),
        NightMatchColors.chalk.withValues(alpha: 0),
      ],
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        space.rect(10, 10, 370, 824),
        Radius.circular(space.length(20)),
      ),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = space.length(1)
        ..color = NightMatchColors.chalk.withValues(alpha: 0.06),
    );

    final chalk = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = space.length(2.2)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = look.chalk;

    _paintCross(canvas, space, chalk, 44, 142, 22);
    canvas.drawCircle(space.point(334, 118), space.length(13), chalk);
    _paintCross(canvas, space, chalk, 312, 612, 20);
    canvas.drawCircle(space.point(66, 706), space.length(12), chalk);

    final topArrow = Path()
      ..moveTo(space.x(78), space.y(176))
      ..quadraticBezierTo(
        space.x(160),
        space.y(96),
        space.x(296),
        space.y(124),
      );
    _paintDashed(canvas, topArrow, chalk, space.length(7), space.length(8));
    canvas
      ..drawLine(space.point(296, 124), space.point(284, 116), chalk)
      ..drawLine(space.point(296, 124), space.point(283, 129), chalk);

    final bottomArrow = Path()
      ..moveTo(space.x(316), space.y(648))
      ..quadraticBezierTo(
        space.x(220),
        space.y(730),
        space.x(96),
        space.y(700),
      );
    _paintDashed(canvas, bottomArrow, chalk, space.length(7), space.length(8));
    canvas
      ..drawLine(space.point(96, 700), space.point(108, 694), chalk)
      ..drawLine(space.point(96, 700), space.point(107, 708), chalk);

    final box = Path()
      ..moveTo(space.x(95), space.y(844))
      ..lineTo(space.x(95), space.y(748))
      ..lineTo(space.x(295), space.y(748))
      ..lineTo(space.x(295), space.y(844));
    canvas
      ..drawPath(box, chalk)
      ..drawArc(
        Rect.fromCircle(
          center: space.point(195, 748),
          radius: space.length(45),
        ),
        math.pi,
        math.pi,
        false,
        chalk,
      );

    final topLine = Path()
      ..moveTo(space.x(20), space.y(40))
      ..lineTo(space.x(370), space.y(40));
    _paintDashed(canvas, topLine, chalk, space.length(2), space.length(10));

    final mePaint = Paint()..color = look.me;
    final rivalPaint = Paint()..color = look.rival;
    final tokenRadius = space.length(7);
    canvas
      ..drawCircle(space.point(66, 176), tokenRadius, mePaint)
      ..drawCircle(space.point(316, 648), tokenRadius, rivalPaint)
      ..drawCircle(space.point(180, 790), tokenRadius, mePaint)
      ..drawCircle(space.point(250, 806), tokenRadius, rivalPaint);
  }

  void _paintCross(
    Canvas canvas,
    DesignSpace space,
    Paint paint,
    double x,
    double y,
    double span,
  ) {
    canvas
      ..drawLine(space.point(x, y), space.point(x + span, y + span), paint)
      ..drawLine(space.point(x + span, y), space.point(x, y + span), paint);
  }

  void _paintDashed(
    Canvas canvas,
    Path path,
    Paint paint,
    double dash,
    double gap,
  ) {
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final end = math.min(distance + dash, metric.length);
        canvas.drawPath(metric.extractPath(distance, end), paint);
        distance += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(TacticsBoardPainter oldDelegate) =>
      oldDelegate.look != look;
}
