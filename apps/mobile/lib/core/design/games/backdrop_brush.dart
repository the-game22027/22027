import 'dart:math' as math;

import 'package:flutter/painting.dart';

/// What the backdrop drawings share. They draw around the stage's centre, on a stage 210 high.
class BackdropBrush {
  const BackdropBrush(this.canvas, this.width);

  final Canvas canvas;

  /// The stage's width in the same units as its height of 210.
  final double width;

  static Paint fill(Color color) => Paint()..color = color;

  static Paint stroke(Color color, [double width = 2]) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = width;

  void dashedLine(
    Offset from,
    Offset to,
    Paint paint,
    double dash,
    double gap,
  ) {
    final length = (to - from).distance;
    final step = (to - from) / length;
    for (var at = 0.0; at < length; at += dash + gap) {
      canvas.drawLine(
        from + step * at,
        from + step * math.min(at + dash, length),
        paint,
      );
    }
  }

  void polygon(List<Offset> points, Paint paint) =>
      canvas.drawPath(Path()..addPolygon(points, true), paint);

  List<Offset> hexagon(double radius) => [
    for (var corner = 0; corner < 6; corner++)
      Offset.fromDirection(math.pi / 3 * corner - math.pi / 2, radius),
  ];

  /// A card of the size, turned by [angle].
  void turnedCard(Size size, double angle, Paint paint) {
    canvas
      ..save()
      ..rotate(angle)
      ..drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset.zero,
            width: size.width,
            height: size.height,
          ),
          const Radius.circular(14),
        ),
        paint,
      )
      ..restore();
  }
}
