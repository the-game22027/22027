import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/design/worlds/design_space.dart';
import 'package:the_game/core/design/worlds/world_layers.dart';
import 'package:the_game/features/battles/games/vault/presentation/widgets/vault_world.dart';

/// Paints [VaultLook]: vault door rings, 48 dial ticks, 8 bolts, 2 hinges, rays, bottom fade.
class VaultPainter extends CustomPainter {
  VaultPainter(this.look);

  final VaultLook look;

  @override
  void paint(Canvas canvas, Size size) {
    final space = DesignSpace(size);
    final doorCenter = space.point(195, 300);

    paintRadialGlow(
      canvas,
      space.rect(-165, -20, 720, 640),
      colors: [look.glow, NightMatchColors.pitchNight.withValues(alpha: 0)],
    );
    if (look.ray.a > 0) _paintRays(canvas, doorCenter, space.length(240));

    final outerRadius = space.length(230);
    canvas.drawCircle(
      doorCenter,
      outerRadius,
      Paint()
        ..shader =
            RadialGradient(
              colors: [
                NightMatchColors.raised.withValues(alpha: 0.72),
                NightMatchColors.card.withValues(alpha: 0.90),
              ],
              stops: const [0, 0.7],
            ).createShader(
              Rect.fromCircle(center: doorCenter, radius: outerRadius),
            ),
    );
    paintRing(
      canvas,
      doorCenter,
      outerRadius: outerRadius,
      strokeWidth: space.length(2),
      color: look.steel,
    );
    _paintDialTicks(canvas, doorCenter, space);
    paintRing(
      canvas,
      doorCenter,
      outerRadius: space.length(190),
      strokeWidth: space.length(1),
      color: look.steel,
    );
    _paintBoltsAndHinges(canvas, doorCenter, space);

    if (look.tint.a > 0) {
      canvas.drawRect(Offset.zero & size, Paint()..color = look.tint);
    }
    final bottomFade = Rect.fromLTWH(
      0,
      size.height - space.y(360),
      size.width,
      space.y(360),
    );
    canvas.drawRect(
      bottomFade,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [
            NightMatchColors.pitchNight,
            NightMatchColors.pitchNight.withValues(alpha: 0),
          ],
          stops: const [0.55, 1.0],
        ).createShader(bottomFade),
    );
  }

  void _paintRays(Canvas canvas, Offset center, double radius) {
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [look.ray, look.ray.withValues(alpha: 0)],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    for (var i = 0; i < 20; i++) {
      final start = (i * 18) * math.pi / 180;
      const sweep = 4 * math.pi / 180;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        start,
        sweep,
        true,
        paint,
      );
    }
  }

  void _paintDialTicks(Canvas canvas, Offset center, DesignSpace space) {
    final paint = Paint()
      ..color = look.tick
      ..strokeWidth = space.length(1.5)
      ..strokeCap = StrokeCap.round;
    final inner = space.length(192);
    final outer = space.length(210);
    for (var i = 0; i < 48; i++) {
      final angle = i * (math.pi * 2 / 48);
      final cos = math.cos(angle);
      final sin = math.sin(angle);
      canvas.drawLine(
        Offset(center.dx + inner * cos, center.dy + inner * sin),
        Offset(center.dx + outer * cos, center.dy + outer * sin),
        paint,
      );
    }
  }

  void _paintBoltsAndHinges(Canvas canvas, Offset center, DesignSpace space) {
    final fill = Paint()
      ..color = NightMatchColors.pitchNight.withValues(alpha: 0.9);
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = space.length(1.5)
      ..color = look.steel;
    final orbit = space.length(205);
    final boltRadius = space.length(7);
    for (var i = 0; i < 8; i++) {
      final angle = (math.pi * 2 * i) / 8 + math.pi / 8;
      final pos = Offset(
        center.dx + orbit * math.cos(angle),
        center.dy + orbit * math.sin(angle),
      );
      canvas
        ..drawCircle(pos, boltRadius, fill)
        ..drawCircle(pos, boltRadius, stroke);
    }
    for (final top in [190.0, 340.0]) {
      final hinge = RRect.fromRectAndRadius(
        space.rect(-14, top, 34, 70),
        Radius.circular(space.length(8)),
      );
      canvas.drawRRect(hinge, stroke);
    }
  }

  @override
  bool shouldRepaint(VaultPainter oldDelegate) => oldDelegate.look != look;
}
