import 'package:flutter/widgets.dart';

/// A football boot, the mark of an assist (the app has no boot icon among its SVGs).
class ForgedBootIcon extends StatelessWidget {
  const ForgedBootIcon({required this.color, this.size = 20, super.key});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size(size * 1.3, size), painter: _BootPainter(color));
}

class _BootPainter extends CustomPainter {
  const _BootPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final shoe = Path()
      ..moveTo(w * .06, h * .18)
      ..lineTo(w * .40, h * .18)
      ..quadraticBezierTo(w * .46, h * .55, w * .72, h * .62)
      ..quadraticBezierTo(w * .98, h * .68, w * .98, h * .84)
      ..lineTo(w * .06, h * .84)
      ..close();
    canvas.drawPath(shoe, Paint()..color = color);
    final studs = Paint()..color = color;
    for (final x in [.16, .38, .60, .82]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(w * x, h * .88, w * .09, h * .12),
          const Radius.circular(1),
        ),
        studs,
      );
    }
  }

  @override
  bool shouldRepaint(_BootPainter old) => old.color != color;
}
