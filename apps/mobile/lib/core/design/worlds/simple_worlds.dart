import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/night_match_colors.dart';

/// The two plain worlds the PO chose on the canvas (artboards `RankingWorldA` and `SquadWorldA`,
/// 2026-11-29): a dark base, one soft light and a few very faint shapes. They are drawn in code,
/// 390 x 844 artboard units scaled to the screen, and sit under solid cards.
enum SimpleWorld { podiumGlow, linkedDots }

class SimpleWorldView extends StatelessWidget {
  const SimpleWorldView(this.world, {super.key});

  final SimpleWorld world;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: NightMatchColors.studioNight,
    child: SizedBox.expand(
      child: CustomPaint(
        painter: switch (world) {
          SimpleWorld.podiumGlow => const _PodiumGlowPainter(),
          SimpleWorld.linkedDots => const _LinkedDotsPainter(),
        },
      ),
    ),
  );
}

void _paintGlow(
  Canvas canvas,
  Size size,
  Offset center,
  double radius,
  Color color,
  double opacity,
) {
  final scale = size.width / 390;
  canvas.drawRect(
    Offset.zero & size,
    Paint()
      ..shader = ui.Gradient.radial(center * scale, radius * scale, [
        color.withValues(alpha: opacity),
        color.withValues(alpha: 0),
      ]),
  );
}

void _paintBottomFade(Canvas canvas, Size size) {
  canvas.drawRect(
    Offset.zero & size,
    Paint()
      ..shader = ui.Gradient.linear(
        Offset(0, size.height * 0.55),
        Offset(0, size.height),
        [
          NightMatchColors.studioNight.withValues(alpha: 0),
          NightMatchColors.studioNight.withValues(alpha: 0.9),
        ],
      ),
  );
}

class _PodiumGlowPainter extends CustomPainter {
  const _PodiumGlowPainter();

  @override
  void paint(Canvas canvas, Size size) {
    _paintGlow(
      canvas,
      size,
      const Offset(195, 150),
      280,
      NightMatchColors.accent,
      0.14,
    );
    final scale = size.width / 390;
    final step = Paint()
      ..color = NightMatchColors.chalk.withValues(alpha: 0.035);
    for (final (x, y, w, h) in const [
      (135.0, 520.0, 120.0, 324.0),
      (11.0, 610.0, 120.0, 234.0),
      (259.0, 650.0, 120.0, 194.0),
    ]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x * scale, y * scale, w * scale, h * scale),
          Radius.circular(10 * scale),
        ),
        step,
      );
    }
    _paintBottomFade(canvas, size);
  }

  @override
  bool shouldRepaint(_PodiumGlowPainter oldDelegate) => false;
}

class _LinkedDotsPainter extends CustomPainter {
  const _LinkedDotsPainter();

  static const _points = [
    Offset(40, 200),
    Offset(120, 260),
    Offset(70, 340),
    Offset(200, 300),
    Offset(290, 230),
    Offset(340, 330),
    Offset(250, 400),
    Offset(130, 430),
    Offset(330, 470),
    Offset(60, 520),
    Offset(210, 540),
    Offset(300, 600),
    Offset(120, 640),
  ];
  static const _links = [
    (0, 1),
    (1, 3),
    (3, 4),
    (4, 5),
    (3, 6),
    (6, 7),
    (7, 2),
    (2, 9),
    (6, 8),
    (8, 5),
    (7, 10),
    (10, 11),
    (10, 12),
    (9, 12),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    _paintGlow(
      canvas,
      size,
      const Offset(60, 160),
      260,
      NightMatchColors.rival,
      0.10,
    );
    final scale = size.width / 390;
    final line = Paint()
      ..color = NightMatchColors.rival.withValues(alpha: 0.12)
      ..strokeWidth = scale;
    for (final (from, to) in _links) {
      canvas.drawLine(_points[from] * scale, _points[to] * scale, line);
    }
    final dot = Paint()..color = NightMatchColors.rival.withValues(alpha: 0.22);
    for (final point in _points) {
      canvas.drawCircle(point * scale, 3 * scale, dot);
    }
    _paintBottomFade(canvas, size);
  }

  @override
  bool shouldRepaint(_LinkedDotsPainter oldDelegate) => false;
}
