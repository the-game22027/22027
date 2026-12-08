import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:the_game/core/design/night_match_colors.dart';

/// The things of a match the game words play with (PO, 2026-12-06: "the game should look like
/// football"): a ball and a referee's card. Drawn in stage points, centred on where they are.

/// A classic ball: white leather with a dark pentagon in the middle and five more at its edge,
/// lit from the top left. [spin] turns the patches, in radians.
void paintFootball(Canvas canvas, Offset center, double radius, double spin) {
  final ball = Rect.fromCircle(center: center, radius: radius);
  canvas
    ..save()
    ..clipPath(Path()..addOval(ball))
    ..drawRect(
      ball,
      Paint()
        ..shader = ui.Gradient.radial(
          center + Offset(-radius * 0.35, -radius * 0.4),
          radius * 1.5,
          [NightMatchColors.ink, const Color(0xFF9AA4BD)],
        ),
    );
  const patchColor = Color(0xFF232B45);
  final patch = Paint()..color = patchColor;
  final seam = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = radius * 0.045
    ..strokeCap = StrokeCap.round
    ..color = patchColor.withValues(alpha: 0.55);
  final middle = _pentagon(center, radius * 0.33, spin);
  // Five pentagons around it, in the direction of its corners, a point turned to the middle;
  // the rim cuts them, the way the sphere turns away.
  final outer = [
    for (var side = 0; side < 5; side++)
      _pentagon(
        center + _directionOf(spin + side * 2 * math.pi / 5) * radius * 0.98,
        radius * 0.33,
        spin + side * 2 * math.pi / 5 + math.pi,
      ),
  ];
  for (var side = 0; side < 5; side++) {
    final next = outer[(side + 1) % 5];
    final (from, to) = _findClosestCorners(outer[side].corners, next.corners);
    final across = Offset.lerp(from, to, 0.5)!;
    // The white hexagons' seams: corner to corner, between neighbours, and out to the rim.
    canvas
      ..drawLine(middle.corners[side], outer[side].corners[0], seam)
      ..drawLine(from, to, seam)
      ..drawLine(
        across,
        center + (across - center) / (across - center).distance * radius,
        seam,
      )
      ..drawPath(outer[side].path, patch);
  }
  canvas
    ..drawPath(middle.path, patch)
    ..drawOval(
      Rect.fromCenter(
        center: center + Offset(-radius * 0.4, -radius * 0.5),
        width: radius * 0.42,
        height: radius * 0.24,
      ),
      Paint()..color = NightMatchColors.ink.withValues(alpha: 0.45),
    )
    ..restore()
    // A light rim keeps the ball round where a dark patch meets the night.
    ..drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = radius * 0.07
        ..color = const Color(0xFFB8C1D6),
    );
}

Offset _directionOf(double angle) =>
    Offset(math.cos(angle - math.pi / 2), math.sin(angle - math.pi / 2));

(Offset, Offset) _findClosestCorners(List<Offset> first, List<Offset> second) {
  var best = (first.first, second.first);
  for (final a in first) {
    for (final b in second) {
      if ((a - b).distance < (best.$1 - best.$2).distance) best = (a, b);
    }
  }
  return best;
}

({Path path, List<Offset> corners}) _pentagon(
  Offset center,
  double radius,
  double spin,
) {
  final corners = [
    for (var corner = 0; corner < 5; corner++)
      center +
          Offset(
                math.cos(spin + corner * 2 * math.pi / 5 - math.pi / 2),
                math.sin(spin + corner * 2 * math.pi / 5 - math.pi / 2),
              ) *
              radius,
  ];
  return (path: Path()..addPolygon(corners, true), corners: corners);
}

/// The referee's card held up: a red card turned by [turn] radians, with a sheen across it.
void paintRefereeCard(
  Canvas canvas,
  Offset center,
  double width,
  double turn, {
  double opacity = 1,
}) {
  final card = Rect.fromCenter(
    center: Offset.zero,
    width: width,
    height: width * 1.4,
  );
  final shape = RRect.fromRectAndRadius(card, Radius.circular(width * 0.12));
  canvas
    ..save()
    ..translate(center.dx, center.dy)
    ..rotate(turn)
    ..drawRRect(
      shape.shift(Offset(width * 0.06, width * 0.1)),
      Paint()
        ..color = NightMatchColors.pitchNight.withValues(alpha: 0.5 * opacity),
    )
    ..drawRRect(
      shape,
      Paint()
        ..shader = ui.Gradient.linear(card.topLeft, card.bottomRight, [
          const Color(0xFFFF5A5F).withValues(alpha: opacity),
          const Color(0xFFD7263D).withValues(alpha: opacity),
        ]),
    )
    ..clipRRect(shape)
    ..drawPath(
      Path()
        ..moveTo(card.left, card.top + card.height * 0.35)
        ..lineTo(card.right, card.top + card.height * 0.05)
        ..lineTo(card.right, card.top + card.height * 0.22)
        ..lineTo(card.left, card.top + card.height * 0.52)
        ..close(),
      Paint()..color = NightMatchColors.ink.withValues(alpha: 0.16 * opacity),
    )
    ..restore();
}
