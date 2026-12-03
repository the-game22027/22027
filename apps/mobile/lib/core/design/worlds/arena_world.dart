import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/design/worlds/world_loop.dart';
import 'package:the_game/core/design/worlds/world_motes.dart';

/// The world behind the play home: a pitch at night seen from the tunnel mouth. The centre circle
/// sends out slow ripples like a sonar, two floodlight cones sweep across the grass and a few
/// lights drift up. Everything is drawn in code, quiet enough to sit under solid cards.
class ArenaWorld extends StatelessWidget {
  const ArenaWorld({super.key});

  @override
  Widget build(BuildContext context) => const ColoredBox(
    color: NightMatchColors.pitchNight,
    child: SizedBox.expand(child: _ArenaLoop()),
  );
}

class _ArenaLoop extends StatelessWidget {
  const _ArenaLoop();

  @override
  Widget build(BuildContext context) => const WorldLoop(
    period: Duration(seconds: 28),
    painterFor: _ArenaPainter.new,
  );
}

class _ArenaPainter extends CustomPainter {
  _ArenaPainter(this.loop) : super(repaint: loop);

  final Animation<double> loop;

  static const _grass = Color(0xFF0C241F);

  @override
  void paint(Canvas canvas, Size size) {
    final t = loop.value;
    final width = size.width;
    final height = size.height;
    final center = Offset(width / 2, height * 0.34);
    _paintGrass(canvas, size);
    _paintCones(canvas, size, t);
    _paintCircle(canvas, center, width);
    _paintRipples(canvas, center, width, t);
    paintWorldMotes(
      canvas,
      size,
      loop: t,
      color: NightMatchColors.floodlight,
      count: 26,
      brightness: 0.55,
    );
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader =
            ui.Gradient.linear(Offset(0, height * 0.5), Offset(0, height), [
              NightMatchColors.pitchNight.withValues(alpha: 0),
              NightMatchColors.pitchNight.withValues(alpha: 0.96),
            ]),
    );
  }

  void _paintGrass(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = ui.Gradient.radial(
          Offset(size.width / 2, size.height * 0.34),
          size.width * 0.95,
          [_grass, NightMatchColors.pitchNight],
        ),
    );
  }

  void _paintCones(Canvas canvas, Size size, double t) {
    final length = size.height * 0.85;
    for (final side in [-1.0, 1.0]) {
      final origin = Offset(size.width / 2 + side * size.width * 0.5, -12);
      final lean = -side * (0.34 + 0.08 * math.sin(math.pi * 2 * t + side));
      const spread = 0.2;
      Offset tip(double angle) =>
          origin + Offset(math.sin(angle), math.cos(angle)) * length;
      final cone = Path()
        ..moveTo(origin.dx, origin.dy)
        ..lineTo(tip(lean - spread).dx, tip(lean - spread).dy)
        ..lineTo(tip(lean + spread).dx, tip(lean + spread).dy)
        ..close();
      canvas.drawPath(
        cone,
        Paint()
          ..shader = ui.Gradient.linear(origin, tip(lean), [
            NightMatchColors.floodlight.withValues(alpha: 0.17),
            NightMatchColors.floodlight.withValues(alpha: 0),
          ]),
      );
    }
  }

  void _paintCircle(Canvas canvas, Offset center, double width) {
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = NightMatchColors.chalk.withValues(alpha: 0.09);
    canvas
      ..drawOval(
        Rect.fromCenter(
          center: center,
          width: width * 0.6,
          height: width * 0.2,
        ),
        line,
      )
      ..drawLine(
        Offset(0, center.dy),
        Offset(width, center.dy),
        line..color = NightMatchColors.chalk.withValues(alpha: 0.05),
      )
      ..drawCircle(
        center,
        3,
        Paint()..color = NightMatchColors.accent.withValues(alpha: 0.6),
      );
  }

  void _paintRipples(Canvas canvas, Offset center, double width, double t) {
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3;
    for (var ring = 0; ring < 3; ring++) {
      final progress = (t * 2 + ring / 3) % 1;
      final radius = width * (0.1 + 0.7 * progress);
      final fadeIn = math.min(1.0, progress * 6);
      line.color = NightMatchColors.accent.withValues(
        alpha: 0.2 * (1 - progress) * fadeIn,
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: center,
          width: radius * 2,
          height: radius * 0.7,
        ),
        line,
      );
    }
  }

  @override
  bool shouldRepaint(_ArenaPainter oldDelegate) => oldDelegate.loop != loop;
}
