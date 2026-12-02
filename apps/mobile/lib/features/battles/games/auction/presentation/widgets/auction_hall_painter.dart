import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/design/worlds/design_space.dart';
import 'package:the_game/core/design/worlds/world_layers.dart';
import 'package:the_game/features/battles/games/auction/presentation/widgets/auction_hall_look.dart';

/// Paints [AuctionHallLook]: two glows, the ticker bands with their bars, the board grid, the
/// podium arcs, an optional tint and the fade at the bottom.
class AuctionHallPainter extends CustomPainter {
  AuctionHallPainter(this.look);

  final AuctionHallLook look;

  @override
  void paint(Canvas canvas, Size size) {
    final space = DesignSpace(size);
    void glow(Rect area, Color color) => paintRadialGlow(
      canvas,
      area,
      colors: [color, NightMatchColors.pitchNight.withValues(alpha: 0)],
    );
    glow(space.rect(-120, -180, 630, 480), look.topGlow);
    glow(space.rect(-60, 240, 510, 420), look.stageGlow);
    _paintTicker(canvas, space, 108, 22, withBars: true);
    final grid = _stroke(space, 1, look.boardGrid);
    for (final x in const <double>[65, 130, 195, 260, 325]) {
      canvas.drawLine(space.point(x, 130), space.point(x, 760), grid);
    }
    for (final y in const <double>[220, 340, 460, 580]) {
      paintDashedPath(
        canvas,
        Path()
          ..moveTo(space.x(24), space.y(y))
          ..lineTo(space.x(366), space.y(y)),
        grid,
        on: space.length(4),
        off: space.length(8),
      );
    }
    _paintPodium(canvas, space);
    _paintTicker(canvas, space, 742, 18, withBars: false);
    final tint = look.tint;
    if (tint != null && tint.a > 0) {
      canvas.drawRect(Offset.zero & size, Paint()..color = tint);
    }
    final fade = space.rect(0, 604, 390, 240);
    canvas.drawRect(
      fade,
      Paint()
        ..shader = ui.Gradient.linear(
          fade.bottomCenter,
          fade.topCenter,
          [
            NightMatchColors.pitchNight.withValues(alpha: 0.96),
            NightMatchColors.pitchNight.withValues(alpha: 0.96),
            NightMatchColors.pitchNight.withValues(alpha: 0),
          ],
          const [0, 0.45, 1],
        ),
    );
  }

  void _paintTicker(
    Canvas canvas,
    DesignSpace space,
    double top,
    double height, {
    required bool withBars,
  }) {
    final band = space.rect(0, top, 390, height);
    canvas.drawRect(band, Paint()..color = look.tickerFill);
    final edge = _stroke(space, 1, look.tickerEdge);
    canvas
      ..drawLine(band.topLeft, band.topRight, edge)
      ..drawLine(band.bottomLeft, band.bottomRight, edge);
    if (!withBars) return;
    // Eight bars spread evenly across the band (`justify-content: space-around`).
    for (var bar = 0; bar < 8; bar++) {
      final centerX = 390 / 8 * (bar + 0.5);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          space.rect(centerX - 12, top + 9.5, 24, 3),
          Radius.circular(space.length(2)),
        ),
        Paint()..color = look.tickerBar,
      );
    }
  }

  void _paintPodium(Canvas canvas, DesignSpace space) {
    final stroke = _stroke(space, 1.6, look.podium);
    canvas
      ..drawArc(space.rect(55, 680, 280, 180), 3.14159, 3.14159, false, stroke)
      ..drawRRect(
        RRect.fromRectAndRadius(
          space.rect(165, 654, 60, 22),
          Radius.circular(space.length(6)),
        ),
        stroke,
      )
      ..drawLine(space.point(195, 676), space.point(195, 736), stroke)
      ..drawLine(space.point(145, 736), space.point(245, 736), stroke);
    paintDashedPath(
      canvas,
      Path()..addArc(space.rect(95, 708, 200, 124), 3.14159, 3.14159),
      stroke,
      on: space.length(5),
      off: space.length(7),
    );
  }

  Paint _stroke(DesignSpace space, double width, Color color) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeWidth = space.length(width)
    ..color = color;

  @override
  bool shouldRepaint(AuctionHallPainter oldDelegate) =>
      oldDelegate.look != look;
}
