part of 'minefield_painter.dart';

/// Blast rays drawn over the minefield when a mine explodes.
extension MinefieldBlastPainting on MinefieldPainter {
  void _paintBlast(Canvas canvas, DesignSpace space) {
    final c = space.point(195, 410);
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = space.length(2)
      ..color = look.blastStroke;
    canvas.drawCircle(c, space.length(56), p);
    for (var i = 0; i < 8; i++) {
      final a = i * (math.pi / 4);
      final r0 = space.length(64);
      final r1 = space.length(84);
      canvas.drawLine(
        c + Offset(math.cos(a) * r0, math.sin(a) * r0),
        c + Offset(math.cos(a) * r1, math.sin(a) * r1),
        p,
      );
    }
  }

  void _drawDashedCircle(
    Canvas canvas,
    Offset center,
    double radius,
    int dashes,
    Color color,
    double strokeWidth,
  ) {
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = strokeWidth
      ..color = color;
    final step = (2 * math.pi) / dashes;
    final sweep = step * 0.45;
    final box = Rect.fromCircle(center: center, radius: radius);
    for (var i = 0; i < dashes; i++) {
      canvas.drawArc(box, i * step, sweep, false, p);
    }
  }
}
