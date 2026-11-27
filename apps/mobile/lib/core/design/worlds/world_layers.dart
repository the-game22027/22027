import 'dart:math' as math;
import 'dart:ui';

/// The layers every world is built from. Each function draws one layer onto a canvas; a world's
/// painter calls them in order, back to front, with its look's numbers.

/// An elliptical glow filling [area], [colors] from the centre outwards at [stops] (CSS
/// `radial-gradient(closest-side, …)`).
void paintRadialGlow(
  Canvas canvas,
  Rect area, {
  required List<Color> colors,
  List<double>? stops,
}) {
  final radius = area.width / 2;
  canvas
    ..save()
    ..translate(area.center.dx, area.center.dy)
    ..scale(1, area.height / area.width);
  final paint = Paint()
    ..shader = Gradient.radial(Offset.zero, radius, colors, stops);
  canvas
    ..drawCircle(Offset.zero, radius, paint)
    ..restore();
}

/// A floodlight beam: [area] turned by [degrees] around its top centre, [color] fading out at
/// 80% of its length, its edges softened by [blur].
void paintBeam(
  Canvas canvas,
  Rect area, {
  required double degrees,
  required Color color,
  required double blur,
}) {
  final pivot = area.topCenter;
  canvas
    ..save()
    ..translate(pivot.dx, pivot.dy)
    ..rotate(degrees * math.pi / 180)
    ..translate(-pivot.dx, -pivot.dy);
  final paint = Paint()
    ..shader = Gradient.linear(
      area.topCenter,
      area.bottomCenter,
      [color, color.withValues(alpha: 0)],
      [0, 0.8],
    )
    ..maskFilter = MaskFilter.blur(BlurStyle.normal, blur);
  canvas
    ..drawRect(area, paint)
    ..restore();
}

/// A circle outline whose outer edge sits at [outerRadius] (CSS `border-box`).
void paintRing(
  Canvas canvas,
  Offset center, {
  required double outerRadius,
  required double strokeWidth,
  required Color color,
}) {
  final paint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = strokeWidth
    ..color = color;
  canvas.drawCircle(center, outerRadius - strokeWidth / 2, paint);
}

/// A grid of dots in [area], one every [spacing] in both directions, fading out towards the top
/// of [area] (an LED wall seen from the floor).
void paintFadingDotGrid(
  Canvas canvas,
  Rect area, {
  required double spacing,
  required double dotRadius,
  required Color color,
}) {
  final paint = Paint();
  final columns = (area.width / spacing).ceil();
  for (var top = area.top; top < area.bottom; top += spacing) {
    final centerY = top + spacing / 2;
    final fade = 0.95 * (centerY - area.top) / area.height;
    paint.color = color.withValues(alpha: color.a * fade.clamp(0, 1));
    for (var column = 0; column < columns; column++) {
      final centerX = area.left + column * spacing + spacing / 2;
      canvas.drawCircle(Offset(centerX, centerY), dotRadius, paint);
    }
  }
}

/// Round lamps at [centers], each with a soft halo of [glowColor] spread by [glowBlur].
void paintLamps(
  Canvas canvas,
  List<Offset> centers, {
  required double radius,
  required Color color,
  required Color glowColor,
  required double glowBlur,
}) {
  final glow = Paint()
    ..color = glowColor
    ..maskFilter = MaskFilter.blur(BlurStyle.normal, glowBlur / 2);
  final lamp = Paint()..color = color;
  for (final center in centers) {
    if (glowColor.a > 0) canvas.drawCircle(center, radius * 1.6, glow);
    canvas.drawCircle(center, radius, lamp);
  }
}
