import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/games/lineup/presentation/widgets/dressing_room_painter.dart';

/// Paints the pitch markings inside `LineupPitchCard` (`LineupPlay.dc.html`).
class LineupPitchMarkingsPainter extends CustomPainter {
  const LineupPitchMarkingsPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..color = NightMatchColors.chalk.withValues(alpha: 0.08);
    final midY = size.height / 2;
    canvas
      ..drawLine(Offset(0, midY), Offset(size.width, midY), paint)
      ..drawCircle(Offset(size.width / 2, midY), 38, paint)
      ..drawRect(Rect.fromLTWH((size.width - 160) / 2, -1, 160, 52), paint)
      ..drawRect(
        Rect.fromLTWH((size.width - 160) / 2, size.height - 51, 160, 52),
        paint,
      );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Paints a slot circle on the pitch, dashed when empty and solid once hinted or placed.
class LineupSlotCirclePainter extends CustomPainter {
  const LineupSlotCirclePainter({
    required this.fill,
    required this.borderColor,
    required this.isDashed,
  });

  final Color fill;
  final Color borderColor;
  final bool isDashed;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 0.75;
    canvas.drawCircle(center, radius, Paint()..color = fill);
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = borderColor;
    if (!isDashed) {
      canvas.drawCircle(center, radius, stroke);
      return;
    }
    const segments = 12;
    const sweep = (2 * math.pi / segments) * 0.58;
    for (var i = 0; i < segments; i++) {
      final start = (2 * math.pi / segments) * i;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        start,
        sweep,
        false,
        stroke,
      );
    }
  }

  @override
  bool shouldRepaint(LineupSlotCirclePainter old) =>
      old.fill != fill ||
      old.borderColor != borderColor ||
      old.isDashed != isDashed;
}

/// Paints the small jersey inside a placed pitch slot.
class LineupMiniShirtPainter extends CustomPainter {
  const LineupMiniShirtPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(
      buildJerseyPath(Offset(size.width / 2, size.height / 2), 0.40),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(LineupMiniShirtPainter old) => old.color != color;
}
