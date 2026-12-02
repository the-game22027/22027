import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/design/worlds/design_space.dart';
import 'package:the_game/core/design/worlds/world_layers.dart';
import 'package:the_game/features/battles/games/imposter/presentation/widgets/spotlight_world.dart';

/// Paints [SpotlightLook]: the beam on the seat in focus, the table, the seats around it, the
/// lamp and its cord, an optional red tint and the fade at the bottom (`Spotlight`).
class SpotlightPainter extends CustomPainter {
  SpotlightPainter(this.look);

  final SpotlightLook look;

  Offset _seatAt(int index) {
    final angle = math.pi / 2 + math.pi * 2 * index / look.seats;
    return Offset(195 + 150 * math.cos(angle), 470 + 150 * math.sin(angle));
  }

  @override
  void paint(Canvas canvas, Size size) {
    final space = DesignSpace(size);
    final target = look.focus >= 0 && look.focus < look.seats
        ? _seatAt(look.focus)
        : const Offset(195, 470);
    paintRadialGlow(
      canvas,
      space.rect(target.dx - 210, target.dy - 210, 420, 420),
      colors: [
        look.light.withValues(alpha: look.beam),
        NightMatchColors.pitchNight.withValues(alpha: 0),
      ],
    );
    final table = space.point(195, 470);
    canvas.drawCircle(
      table,
      space.length(120),
      Paint()
        ..color = Color.lerp(
          NightMatchColors.pitchNight,
          NightMatchColors.card,
          0.5,
        )!,
    );
    paintRing(
      canvas,
      table,
      outerRadius: space.length(120),
      strokeWidth: space.length(1.5),
      color: look.light.withValues(alpha: 0.20),
    );
    paintDashedPath(
      canvas,
      Path()
        ..addOval(Rect.fromCircle(center: table, radius: space.length(59.5))),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = space.length(1)
        ..color = NightMatchColors.chalk.withValues(alpha: 0.08),
      on: space.length(3),
      off: space.length(3),
    );
    for (var index = 0; index < look.seats; index++) {
      final seat = _seatAt(index);
      final center = space.point(seat.dx, seat.dy);
      final isLit = index == look.focus;
      if (isLit) {
        canvas.drawCircle(
          center,
          space.length(15),
          Paint()
            ..color = look.light.withValues(alpha: 0.6)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
        );
      }
      canvas.drawCircle(
        center,
        space.length(15),
        Paint()
          ..color = isLit
              ? look.light.withValues(alpha: 0.85)
              : NightMatchColors.card,
      );
      paintRing(
        canvas,
        center,
        outerRadius: space.length(15),
        strokeWidth: space.length(isLit ? 2 : 1),
        color: isLit
            ? look.light
            : NightMatchColors.chalk.withValues(alpha: 0.16),
      );
    }
    final cord = space.rect(190, 0, 10, 96);
    canvas.drawRect(
      cord,
      Paint()
        ..shader = ui.Gradient.linear(cord.topCenter, cord.bottomCenter, [
          NightMatchColors.chalk.withValues(alpha: 0.10),
          NightMatchColors.chalk.withValues(alpha: 0.02),
        ]),
    );
    final lamp = RRect.fromRectAndCorners(
      space.rect(165, 92, 60, 22),
      topLeft: Radius.circular(space.length(30)),
      topRight: Radius.circular(space.length(30)),
      bottomLeft: Radius.circular(space.length(6)),
      bottomRight: Radius.circular(space.length(6)),
    );
    canvas
      ..drawRRect(lamp, Paint()..color = NightMatchColors.raised)
      ..drawRRect(
        lamp,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = space.length(1)
          ..color = NightMatchColors.chalk.withValues(alpha: 0.12),
      );
    if (look.tint > 0) {
      canvas.drawRect(
        Offset.zero & size,
        Paint()..color = NightMatchColors.wrong.withValues(alpha: look.tint),
      );
    }
    final fade = space.rect(0, 564, 390, 280);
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
  bool shouldRepaint(SpotlightPainter oldDelegate) => oldDelegate.look != look;
}
