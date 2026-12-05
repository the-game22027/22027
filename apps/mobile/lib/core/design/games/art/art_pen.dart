import 'dart:math' as math;

import 'package:flutter/animation.dart';
import 'package:flutter/painting.dart';

/// What every game scene (artboard `GameArt`) draws with. A scene draws on a stage 390 wide and
/// 200 high, as the artboard's SVG does, and reads the loop's time `t`, which runs 0 to 1.
class ArtPen {
  const ArtPen(this.canvas);

  final Canvas canvas;

  static const stageWidth = 390.0;
  static const stageHeight = 200.0;

  /// Where a scene's parts (shirts, cards, chips, digits) must stay. A card is about 173 × 112, so
  /// the `slice` scaling shows only x 40 to 349 of the stage; a part inside this zone is never cut.
  /// Light (anything painted with a gradient) and faint texture (alpha under 0.1) may run to the
  /// stage's edges: they are meant to fade out there.
  static const safeZone = Rect.fromLTRB(45, 0, 345, stageHeight);

  static Paint fill(Color color) => Paint()..color = color;

  static Paint stroke(Color color, [double width = 2]) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  void roundRect(Rect rect, double radius, Paint paint) => canvas.drawRRect(
    RRect.fromRectAndRadius(rect, Radius.circular(radius)),
    paint,
  );

  /// A rounded rect turned by [degrees] around its centre.
  void turnedRect(Rect rect, double radius, double degrees, Paint paint) {
    canvas
      ..save()
      ..translate(rect.center.dx, rect.center.dy)
      ..rotate(degrees * math.pi / 180);
    roundRect(rect.shift(-rect.center), radius, paint);
    canvas.restore();
  }

  void glowCircle(Offset center, double radius, Color color, double alpha) {
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = RadialGradient(
          colors: [
            color.withValues(alpha: alpha),
            color.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: center, radius: radius)),
    );
  }

  void text(
    String value,
    Offset center, {
    required double size,
    required Color color,
    String family = 'Oswald',
    FontWeight weight = FontWeight.w700,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: value,
        style: TextStyle(
          fontFamily: family,
          fontSize: size,
          fontWeight: weight,
          color: color,
          height: 1,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(
      canvas,
      center - Offset(painter.width / 2, painter.height / 2),
    );
  }

  /// A football shirt centred on [center], [size] wide.
  static Path shirt(Offset center, double size) {
    final unit = size / 60;
    Offset at(double x, double y) => center + Offset(x * unit, y * unit);
    final neckLeft = at(-8, -27);
    final neckRight = at(8, -27);
    return Path()
      ..moveTo(at(-20, -22).dx, at(-20, -22).dy)
      ..lineTo(neckLeft.dx, neckLeft.dy)
      ..quadraticBezierTo(
        at(0, -20).dx,
        at(0, -20).dy,
        neckRight.dx,
        neckRight.dy,
      )
      ..lineTo(at(20, -22).dx, at(20, -22).dy)
      ..lineTo(at(29, -8).dx, at(29, -8).dy)
      ..lineTo(at(20, -3).dx, at(20, -3).dy)
      ..lineTo(at(18, 27).dx, at(18, 27).dy)
      ..lineTo(at(-18, 27).dx, at(-18, 27).dy)
      ..lineTo(at(-20, -3).dx, at(-20, -3).dy)
      ..lineTo(at(-29, -8).dx, at(-29, -8).dy)
      ..close();
  }

  /// A pointy-top hexagon of [radius] around [center].
  static Path hexagon(Offset center, double radius) => Path()
    ..addPolygon([
      for (var corner = 0; corner < 6; corner++)
        center +
            Offset.fromDirection(math.pi / 3 * corner - math.pi / 2, radius),
    ], true);
}

/// [t] moved back by [delay] (both in loop fractions), wrapped into 0 to 1.
double shiftLoopTime(double t, double delay) => (t - delay) % 1;

/// [t] played [times] times per loop.
double repeatLoopTime(double t, int times) => (t * times) % 1;

/// 0, up to 1 at half the loop, back to 0: a breath.
double breathe(double t) => 0.5 - 0.5 * math.cos(2 * math.pi * t);

/// How much of a clue shows at [t]: hidden, fades in, stays, fades out (the canvas's `artClue`).
double clueOpacityAt(double t) {
  if (t < 0.15) return 0;
  if (t < 0.25) return (t - 0.15) / 0.1;
  if (t < 0.85) return 1;
  return 1 - (t - 0.85) / 0.15;
}

/// Where [t] sits between [from] and [to], clamped to 0 to 1 and eased.
double easeBetween(double t, double from, double to) =>
    Curves.easeInOut.transform(((t - from) / (to - from)).clamp(0.0, 1.0));
