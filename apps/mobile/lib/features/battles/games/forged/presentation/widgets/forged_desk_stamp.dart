import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/worlds/design_space.dart';

/// The big stamp of the desk (artboard `ForgedDesk`): [text] in a rounded frame, tilted −12°
/// around the middle of its box at (195, 408) on the artboard.
void paintForgedStamp(
  Canvas canvas,
  DesignSpace space, {
  required String text,
  required Color color,
}) {
  final painter = TextPainter(
    text: TextSpan(
      text: text,
      style: MatchTypography.nightMatch.headline.copyWith(
        fontSize: space.length(70),
        height: 1.25,
        color: color,
      ),
    ),
    textDirection: TextDirection.rtl,
  )..layout();
  final center = space.point(195, 408);
  final frame = Rect.fromCenter(
    center: center,
    width: painter.width + space.length(54),
    height: painter.height + space.length(10),
  );
  canvas
    ..save()
    ..translate(center.dx, center.dy)
    ..rotate(-12 * math.pi / 180)
    ..translate(-center.dx, -center.dy)
    ..drawRRect(
      RRect.fromRectAndRadius(frame, Radius.circular(space.length(18))),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = space.length(5)
        ..color = color,
    );
  painter
    ..paint(canvas, center - Offset(painter.width / 2, painter.height / 2))
    ..dispose();
  canvas.restore();
}
