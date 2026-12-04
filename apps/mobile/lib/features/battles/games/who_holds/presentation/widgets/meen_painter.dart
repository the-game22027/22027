import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/design/worlds/design_space.dart';
import 'package:the_game/core/design/worlds/world_layers.dart';
import 'package:the_game/features/battles/games/who_holds/presentation/widgets/meen_world.dart';

/// Paints [MeenLook]: felt radial glow, overhead lamp haze, concentric table rims,
/// five faint scattered card silhouettes, optional lose tint, and bottom pitch fade.
class MeenPainter extends CustomPainter {
  MeenPainter(this.look);

  final MeenLook look;

  static const _cards = <(double, double, double)>[
    (78, 300, -14),
    (312, 286, 12),
    (120, 470, 8),
    (276, 476, -10),
    (195, 250, 0),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final space = DesignSpace(size);
    paintRadialGlow(
      canvas,
      space.rect(-120, 120, 630, 520),
      colors: [
        look.light.withValues(alpha: look.felt),
        NightMatchColors.pitchNight.withValues(alpha: 0),
      ],
    );
    paintRadialGlow(
      canvas,
      space.rect(45, -60, 300, 440),
      colors: [
        look.light.withValues(alpha: look.lamp),
        look.light.withValues(alpha: 0),
      ],
    );

    final rimPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = space.length(1.4)
      ..color = look.light.withValues(alpha: look.rim);
    canvas.drawOval(space.rect(-35, 210, 460, 340), rimPaint);
    _paintDashedOval(
      canvas,
      space.rect(-5, 236, 400, 288),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = space.length(1)
        ..color = look.light.withValues(alpha: look.rim),
      dash: space.length(4),
      gap: space.length(8),
    );

    final cardFill = Paint()
      ..color = look.light.withValues(alpha: look.card * 0.25);
    final cardStroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = space.length(1.4)
      ..color = look.light.withValues(alpha: look.card);
    final lineStroke = Paint()
      ..strokeWidth = space.length(1.2)
      ..strokeCap = StrokeCap.round
      ..color = look.light.withValues(alpha: look.card);

    for (final (x, y, deg) in _cards) {
      canvas.save();
      final center = space.point(x, y);
      canvas
        ..translate(center.dx, center.dy)
        ..rotate(deg * math.pi / 180);
      final rect = Rect.fromCenter(
        center: Offset.zero,
        width: space.length(52),
        height: space.length(72),
      );
      final rrect = RRect.fromRectAndRadius(
        rect,
        Radius.circular(space.length(7)),
      );
      canvas
        ..drawRRect(rrect, cardFill)
        ..drawRRect(rrect, cardStroke)
        ..drawLine(
          Offset(space.length(-12), space.length(-14)),
          Offset(space.length(12), space.length(-14)),
          lineStroke,
        )
        ..drawLine(
          Offset(space.length(-12), space.length(-2)),
          Offset(space.length(12), space.length(-2)),
          lineStroke,
        )
        ..drawLine(
          Offset(space.length(-12), space.length(10)),
          Offset(space.length(2), space.length(10)),
          lineStroke,
        );
      canvas.restore();
    }

    if (look.tint > 0) {
      canvas.drawRect(
        Offset.zero & size,
        Paint()..color = NightMatchColors.wrong.withValues(alpha: look.tint),
      );
    }

    final fade = space.rect(0, 524, 390, 320);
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

  void _paintDashedOval(
    Canvas canvas,
    Rect rect,
    Paint paint, {
    required double dash,
    required double gap,
  }) {
    final path = Path()..addOval(rect);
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
  bool shouldRepaint(MeenPainter oldDelegate) => oldDelegate.look != look;
}
