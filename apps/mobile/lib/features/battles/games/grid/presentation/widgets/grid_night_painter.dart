import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/design/worlds/design_space.dart';
import 'package:the_game/core/design/worlds/world_layers.dart';
import 'package:the_game/features/battles/games/grid/presentation/widgets/grid_night_world.dart';

/// Paints [GridNightWorld] at [loop] (0 to 1, seamless): the lights move in slow circles and the
/// chalk marks rise and wrap around, so the last frame meets the first.
class GridNightPainter extends CustomPainter {
  GridNightPainter({required this.look, required this.loop})
    : super(repaint: loop);

  final GridNightLook look;
  final Animation<double> loop;

  static final _marks = _ChalkMark.scatter(14);

  @override
  void paint(Canvas canvas, Size size) {
    final space = DesignSpace(size);
    final turn = loop.value * 2 * math.pi;
    _paintLight(
      canvas,
      space,
      centre: Offset(90 + 36 * math.sin(turn), 210 + 24 * math.cos(turn)),
      color: NightMatchColors.accent,
      strength: look.myLight,
    );
    _paintLight(
      canvas,
      space,
      centre: Offset(300 + 34 * math.cos(turn), 640 + 28 * math.sin(turn)),
      color: NightMatchColors.rival,
      strength: look.rivalLight,
    );
    final chalk = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = space.length(1.4)
      ..color = NightMatchColors.chalk.withValues(alpha: look.chalk * 0.5);
    // The centre circle and halfway line of the pitch below, barely there.
    canvas
      ..drawCircle(space.point(195, 470), space.length(118), chalk)
      ..drawLine(space.point(-10, 470), space.point(400, 470), chalk);
    for (final mark in _marks) {
      mark.paint(canvas, space, loop.value, look.chalk);
    }
  }

  void _paintLight(
    Canvas canvas,
    DesignSpace space, {
    required Offset centre,
    required Color color,
    required double strength,
  }) => paintRadialGlow(
    canvas,
    space.rect(centre.dx - 290, centre.dy - 240, 580, 480),
    colors: [
      color.withValues(alpha: strength),
      color.withValues(alpha: strength * 0.35),
      color.withValues(alpha: 0),
    ],
    stops: const [0, 0.45, 1],
  );

  @override
  bool shouldRepaint(GridNightPainter oldDelegate) => oldDelegate.look != look;
}

/// One chalk X or O drifting up the screen and turning slowly.
class _ChalkMark {
  _ChalkMark(math.Random random)
    : isCross = random.nextBool(),
      x = 20 + random.nextDouble() * 350,
      startY = random.nextDouble() * 844,
      rises = 1 + random.nextInt(2),
      size = 12 + random.nextDouble() * 16,
      tilt = random.nextDouble() * math.pi,
      weight = 0.5 + random.nextDouble() * 0.5;

  static List<_ChalkMark> scatter(int count) {
    final random = math.Random(11);
    return [for (var i = 0; i < count; i++) _ChalkMark(random)];
  }

  final bool isCross;
  final double x;
  final double startY;

  /// Whole trips up the screen per loop, so the loop stays seamless.
  final int rises;
  final double size;
  final double tilt;
  final double weight;

  void paint(Canvas canvas, DesignSpace space, double loop, double chalk) {
    const height = 884.0;
    final y = (startY - loop * rises * height) % height - 20;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = space.length(2)
      ..color = NightMatchColors.chalk.withValues(alpha: chalk * weight);
    final half = space.length(size / 2);
    canvas
      ..save()
      ..translate(space.x(x), space.y(y))
      ..rotate(tilt + loop * 2 * math.pi * (isCross ? 1 : -1));
    if (isCross) {
      canvas
        ..drawLine(Offset(-half, -half), Offset(half, half), paint)
        ..drawLine(Offset(half, -half), Offset(-half, half), paint);
    } else {
      canvas.drawCircle(Offset.zero, half, paint);
    }
    canvas.restore();
  }
}
