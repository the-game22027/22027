import 'dart:math' as math;

import 'package:flutter/rendering.dart';

import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/design/worlds/design_space.dart';
import 'package:the_game/core/design/worlds/world_layers.dart';
import 'package:the_game/features/battles/games/mines/presentation/widgets/minefield_world.dart';

part 'minefield_painter_blast.dart';

/// Paints the minefield pitch, radar rings, decorative mines, and optional blast
/// rays from `Minefield.dc.html`.
/// A soft radial glow of [color] fading to nothing at [radius] around [center].
void _paintGlow(Canvas canvas, Offset center, double radius, Color color) {
  paintRadialGlow(
    canvas,
    Rect.fromCircle(center: center, radius: radius),
    colors: [color, color.withValues(alpha: 0)],
  );
}

class MinefieldPainter extends CustomPainter {
  const MinefieldPainter({required this.look});

  final MinefieldLook look;

  @override
  void paint(Canvas canvas, Size size) {
    final space = DesignSpace(size);
    final rect = Offset.zero & size;
    canvas.drawRect(rect, Paint()..color = NightMatchColors.pitchNight);

    _paintGlow(canvas, space.point(195, 40), space.length(315), look.topGlow);
    _paintGlow(
      canvas,
      space.point(195, 460),
      space.length(285),
      look.centerGlow,
    );

    _paintPatches(canvas, space);
    _paintPitch(canvas, space);
    _paintRadar(canvas, space);
    _paintMines(canvas, space);
    if (look.blastStroke.a > 0) _paintBlast(canvas, space);

    if (look.tint.a > 0) {
      canvas.drawRect(rect, Paint()..color = look.tint);
    }

    final fadeTop = size.height - space.length(280);
    final fadeRect = Rect.fromLTWH(0, fadeTop, size.width, space.length(280));
    canvas.drawRect(
      fadeRect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          stops: const [0, 0.45, 1],
          colors: [
            NightMatchColors.pitchNight.withValues(alpha: 0.96),
            NightMatchColors.pitchNight.withValues(alpha: 0.96),
            NightMatchColors.pitchNight.withValues(alpha: 0),
          ],
        ).createShader(fadeRect),
    );
  }

  void _paintPatches(Canvas canvas, DesignSpace space) {
    for (final (x, y, r, alpha) in const [
      (101.0, 238.0, 75.0, 0.55),
      (291.0, 525.0, 85.0, 0.50),
      (167.0, 660.0, 95.0, 0.45),
    ]) {
      _paintGlow(
        canvas,
        space.point(x, y),
        space.length(r),
        NightMatchColors.raised.withValues(alpha: alpha),
      );
    }
  }

  void _paintPitch(Canvas canvas, DesignSpace space) {
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = space.length(1.4)
      ..color = look.pitchLine;
    canvas
      ..drawRRect(
        RRect.fromRectAndRadius(
          space.rect(18, 108, 354, 680),
          Radius.circular(space.length(12)),
        ),
        p,
      )
      ..drawLine(space.point(18, 448), space.point(372, 448), p)
      ..drawCircle(space.point(195, 448), space.length(76), p)
      ..drawRect(space.rect(95, 108, 200, 92), p)
      ..drawRect(space.rect(95, 696, 200, 92), p);
  }

  void _paintRadar(Canvas canvas, DesignSpace space) {
    final center = space.point(195, 410);
    final stroke = space.length(1.2);
    _drawDashedCircle(
      canvas,
      center,
      space.length(118),
      32,
      look.radarRing,
      stroke,
    );
    _drawDashedCircle(
      canvas,
      center,
      space.length(176),
      44,
      look.radarRing,
      stroke,
    );
    paintRing(
      canvas,
      center,
      outerRadius: space.length(236),
      strokeWidth: stroke,
      color: look.radarRing,
    );
  }

  void _paintMines(Canvas canvas, DesignSpace space) {
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = space.length(1.6)
      ..color = look.mineStroke;
    for (final (x, y, core, ring, spikes) in const [
      (88.0, 288.0, 11.0, 22.0, 8),
      (304.0, 364.0, 11.0, 24.0, 8),
      (122.0, 596.0, 10.0, 20.0, 4),
      (286.0, 656.0, 10.0, 20.0, 4),
    ]) {
      final c = space.point(x, y);
      canvas.drawCircle(c, space.length(core), p);
      _drawDashedCircle(
        canvas,
        c,
        space.length(ring),
        14,
        look.mineStroke,
        space.length(1.2),
      );
      for (var i = 0; i < spikes; i++) {
        final a = i * (2 * math.pi / spikes);
        final r0 = space.length(core + 5);
        final r1 = space.length(core + 10);
        canvas.drawLine(
          c + Offset(math.cos(a) * r0, math.sin(a) * r0),
          c + Offset(math.cos(a) * r1, math.sin(a) * r1),
          p,
        );
      }
    }
  }

  @override
  bool shouldRepaint(MinefieldPainter old) => old.look != look;
}
