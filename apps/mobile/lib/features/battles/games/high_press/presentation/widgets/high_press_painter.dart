import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/design/worlds/design_space.dart';
import 'package:the_game/core/design/worlds/world_layers.dart';
import 'package:the_game/features/battles/games/high_press/presentation/widgets/high_press_world.dart';

/// Paints the pressing pitch, 5 concentric dashed rings, pressers and centre ball (`HighPress.dc.html`).
class HighPressPainter extends CustomPainter {
  HighPressPainter(this.look);

  final HighPressLook look;

  @override
  void paint(Canvas canvas, Size size) {
    final space = DesignSpace(size);
    paintRadialGlow(
      canvas,
      space.rect(-165, 60, 720, 720),
      colors: [
        look.glowColor,
        NightMatchColors.pitchNight.withValues(alpha: 0),
      ],
    );
    _paintPitch(canvas, space);
    _paintRingsAndPressers(canvas, space);
    _paintBall(canvas, space);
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

  void _paintPitch(Canvas canvas, DesignSpace space) {
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = space.length(1.4)
      ..strokeCap = StrokeCap.round
      ..color = look.linesColor;
    canvas
      ..drawRRect(
        RRect.fromRectAndRadius(
          space.rect(18, 96, 354, 700),
          Radius.circular(space.length(2)),
        ),
        stroke,
      )
      ..drawLine(space.point(18, 446), space.point(372, 446), stroke)
      ..drawCircle(space.point(195, 446), space.length(64), stroke)
      ..drawRect(space.rect(100, 96, 190, 96), stroke)
      ..drawRect(space.rect(150, 96, 90, 36), stroke)
      ..drawArc(
        Rect.fromCircle(
          center: space.point(195, 165),
          radius: space.length(44),
        ),
        0.65,
        math.pi - 1.30,
        false,
        stroke,
      )
      ..drawRect(space.rect(100, 700, 190, 96), stroke)
      ..drawRect(space.rect(150, 760, 90, 36), stroke);
  }

  void _paintRingsAndPressers(Canvas canvas, DesignSpace space) {
    final center = space.point(195, 446);
    final activeDepth = look.depth.round();
    for (var i = 1; i <= 5; i++) {
      final radius = space.length(330.0 - i * 52);
      final isActive = i <= activeDepth;
      final ringPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = space.length(isActive ? 1.5 : 1.0)
        ..color = isActive
            ? look.accent.withValues(alpha: (0.12 + i * 0.05).clamp(0, 1))
            : NightMatchColors.chalk.withValues(alpha: 0.04);
      const dashes = 28;
      const sweep = (2 * math.pi / dashes) * 0.55;
      for (var d = 0; d < dashes; d++) {
        canvas.drawArc(
          Rect.fromCircle(center: center, radius: radius),
          (2 * math.pi / dashes) * d,
          sweep,
          false,
          ringPaint,
        );
      }
      if (!isActive) continue;
      final haloPaint = Paint()..color = look.accent.withValues(alpha: 0.08);
      final dotPaint = Paint()
        ..color = look.accent.withValues(alpha: (0.30 + i * 0.12).clamp(0, 1));
      for (var k = 0; k < 4; k++) {
        final angle = (math.pi * 2 * k) / 4 + i * 0.5;
        final pos = Offset(
          center.dx + radius * math.cos(angle),
          center.dy + radius * math.sin(angle),
        );
        canvas
          ..drawCircle(pos, space.length(9), haloPaint)
          ..drawCircle(pos, space.length(6), dotPaint);
      }
    }
  }

  void _paintBall(Canvas canvas, DesignSpace space) {
    final center = space.point(195, 446);
    canvas
      ..drawCircle(
        center,
        space.length(16),
        Paint()
          ..color = look.accent.withValues(alpha: 0.45)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, space.length(10)),
      )
      ..drawCircle(
        center,
        space.length(10.5),
        Paint()..color = NightMatchColors.ink,
      )
      ..drawCircle(
        center,
        space.length(10.5),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = space.length(3)
          ..color = look.accent.withValues(alpha: 0.90),
      );
  }

  @override
  bool shouldRepaint(HighPressPainter oldDelegate) => oldDelegate.look != look;
}
