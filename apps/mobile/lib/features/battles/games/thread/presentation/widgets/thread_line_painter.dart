import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/design/worlds/design_space.dart';
import 'package:the_game/core/design/worlds/world_layers.dart';
import 'package:the_game/features/battles/games/thread/presentation/widgets/thread_world.dart';

/// Paints [ThreadLook]: a glow, the thread from room 1 at the bottom to the flag at the top, the
/// five doors, the two dots, an optional red tint and the fade at the bottom (`ThreadLine`).
class ThreadLinePainter extends CustomPainter {
  ThreadLinePainter(this.look, this.digits);

  final ThreadLook look;
  final TextStyle digits;

  /// Room 1 at the bottom, the end of the thread at the top (artboard coordinates).
  static const _doors = [
    Offset(120, 720),
    Offset(270, 590),
    Offset(120, 460),
    Offset(270, 330),
    Offset(195, 200),
  ];
  static const _end = Offset(195, 110);

  @override
  void paint(Canvas canvas, Size size) {
    final space = DesignSpace(size);
    paintRadialGlow(
      canvas,
      space.rect(-185, 40, 760, 760),
      colors: [
        look.light.withValues(alpha: look.glow),
        NightMatchColors.pitchNight.withValues(alpha: 0),
      ],
    );
    _paintThread(canvas, space);
    for (final (index, door) in _doors.indexed) {
      _paintDoor(canvas, space, index, door);
    }
    _paintDot(canvas, space, look.myRoom, -38, NightMatchColors.accent);
    _paintDot(canvas, space, look.rivalRoom, 38, NightMatchColors.rival);
    if (look.tint > 0) {
      canvas.drawRect(
        Offset.zero & size,
        Paint()..color = NightMatchColors.wrong.withValues(alpha: look.tint),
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
            NightMatchColors.pitchNight.withValues(alpha: 0.97),
            NightMatchColors.pitchNight.withValues(alpha: 0.97),
            NightMatchColors.pitchNight.withValues(alpha: 0),
          ],
          const [0, 0.5, 1],
        ),
    );
  }

  Color get _lit => look.light.withValues(alpha: 0.85);

  void _paintThread(Canvas canvas, DesignSpace space) {
    Paint stroke(bool isLit) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = space.length(isLit ? 3 : 1.5)
      ..color = isLit ? _lit : NightMatchColors.chalk.withValues(alpha: 0.08);
    canvas.drawLine(space.point(120, 844), space.point(120, 720), stroke(true));
    for (var index = 0; index < 4; index++) {
      final from = _doors[index];
      final to = _doors[index + 1];
      final path = Path()
        ..moveTo(space.x(from.dx), space.y(from.dy))
        ..cubicTo(
          space.x(from.dx),
          space.y(from.dy - 70),
          space.x(to.dx),
          space.y(to.dy + 70),
          space.x(to.dx),
          space.y(to.dy),
        );
      canvas.drawPath(path, stroke(look.myRoom > index));
    }
    // The last stretch to the flag is dashed (`stroke-dasharray="2 8"`).
    final dash = stroke(look.myRoom > 4);
    for (var y = 200.0; y > 110; y -= 10) {
      canvas.drawLine(
        space.point(195, y),
        space.point(195, (y - 2).clamp(110, 200)),
        dash,
      );
    }
  }

  void _paintDoor(Canvas canvas, DesignSpace space, int index, Offset door) {
    final isPassed = look.myRoom > index;
    final isHere = look.myRoom == index;
    final rect = space.rect(door.dx - 28, door.dy - 36, 56, 72);
    final shape = RRect.fromRectAndCorners(
      rect,
      topLeft: Radius.circular(space.length(28)),
      topRight: Radius.circular(space.length(28)),
      bottomLeft: Radius.circular(space.length(6)),
      bottomRight: Radius.circular(space.length(6)),
    );
    if (isHere) {
      canvas.drawRRect(
        shape,
        Paint()
          ..color = look.light.withValues(alpha: 0.35)
          ..maskFilter = const MaskFilter.blur(BlurStyle.outer, 11),
      );
    }
    canvas
      ..drawRRect(shape, Paint()..color = NightMatchColors.card)
      ..drawRRect(
        shape,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = space.length(isPassed || isHere ? 1.5 : 1)
          ..color = isPassed
              ? _lit
              : isHere
              ? NightMatchColors.ink.withValues(alpha: 0.55)
              : NightMatchColors.chalk.withValues(alpha: 0.10),
      );
    final number = TextPainter(
      text: TextSpan(
        text: '${index + 1}',
        style: digits.copyWith(
          fontSize: space.length(20),
          color: isPassed
              ? _lit
              : isHere
              ? NightMatchColors.ink
              : NightMatchColors.chalk.withValues(alpha: 0.18),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    number.paint(
      canvas,
      rect.center - Offset(number.width / 2, number.height / 2),
    );
  }

  void _paintDot(
    Canvas canvas,
    DesignSpace space,
    int room,
    double shift,
    Color color,
  ) {
    final spot = room >= _doors.length ? _end : _doors[room];
    final center = space.point(spot.dx + shift, spot.dy);
    final radius = space.length(9);
    canvas
      ..drawCircle(
        center,
        radius,
        Paint()
          ..color = color.withValues(alpha: 0.7)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
      )
      ..drawCircle(center, radius, Paint()..color = NightMatchColors.pitchNight)
      ..drawCircle(center, radius - space.length(3), Paint()..color = color);
  }

  @override
  bool shouldRepaint(ThreadLinePainter oldDelegate) =>
      oldDelegate.look != look || oldDelegate.digits != digits;
}
