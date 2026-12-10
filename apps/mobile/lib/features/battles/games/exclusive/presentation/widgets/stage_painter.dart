import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/design/worlds/design_space.dart';
import 'package:the_game/core/design/worlds/world_layers.dart';
import 'package:the_game/features/battles/games/exclusive/presentation/widgets/stage_world.dart';

/// Paints [StageLook]: a soft haze from each top corner (no light beams and no lamp fixtures in the
/// app, PO 2026-11-29 and 2026-12-11), the floor glow and ring, two floor lines and the bottom fade.
class StagePainter extends CustomPainter {
  StagePainter(this.look);

  final StageLook look;

  @override
  void paint(Canvas canvas, Size size) {
    final space = DesignSpace(size);
    if (look.tint > 0) {
      canvas.drawRect(
        Offset.zero & size,
        Paint()..color = NightMatchColors.wrong.withValues(alpha: look.tint),
      );
    }
    for (final lampX in [33.0, 357.0]) {
      paintRadialGlow(
        canvas,
        space.rect(lampX - 170, -120, 340, 520),
        colors: [
          look.light.withValues(alpha: look.haze),
          look.light.withValues(alpha: 0),
        ],
      );
    }
    paintRadialGlow(
      canvas,
      space.rect(5, 594, 380, 92),
      colors: [
        look.light.withValues(alpha: look.floor),
        look.light.withValues(alpha: 0),
      ],
    );
    canvas.drawOval(
      space.rect(75, 614, 240, 52),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = space.length(1.4)
        ..color = look.light.withValues(alpha: look.ring),
    );
    final line = Paint()
      ..strokeWidth = space.length(2)
      ..color = NightMatchColors.chalk.withValues(alpha: 0.05);
    for (final y in [700.0, 744.0]) {
      canvas.drawLine(space.point(0, y), space.point(390, y), line);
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

  @override
  bool shouldRepaint(StagePainter oldDelegate) => oldDelegate.look != look;
}
