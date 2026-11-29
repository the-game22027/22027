import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/icons/world_art.dart';
import 'package:the_game/core/design/icons/world_arts.dart';
import 'package:the_game/core/design/worlds/world_loop.dart';
import 'package:the_game/core/design/worlds/world_motes.dart';

/// The world of one game behind its setup screen: the game's scenery from the canvas (lifted so
/// even the faintest chalk shows), an [accent] glow that breathes, a slow band of light and a few
/// drifting lights. It fades into the base colour from [fadeFrom] down, where the cards sit.
class LivingGameWorld extends StatelessWidget {
  const LivingGameWorld({
    required this.art,
    required this.accent,
    this.artLift = 1.8,
    this.fadeFrom = 240,
    super.key,
  });

  final WorldArts art;
  final Color accent;

  /// How much stronger than drawn the scenery is painted (the chalk boards are drawn very faint).
  final double artLift;
  final double fadeFrom;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: art.baseColor,
    child: Stack(
      fit: StackFit.expand,
      children: [
        ColorFiltered(
          colorFilter: ColorFilter.matrix([
            1, 0, 0, 0, 0, //
            0, 1, 0, 0, 0,
            0, 0, 1, 0, 0,
            0, 0, 0, artLift, 0,
          ]),
          child: WorldArt(art),
        ),
        WorldLoop(
          period: const Duration(seconds: 16),
          painterFor: (loop) => _LivingPainter(loop, accent),
        ),
        Positioned(
          top: fadeFrom,
          left: 0,
          right: 0,
          bottom: 0,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  art.baseColor.withValues(alpha: 0),
                  art.baseColor.withValues(alpha: 0.85),
                  art.baseColor,
                ],
                stops: const [0, 0.22, 0.4],
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

class _LivingPainter extends CustomPainter {
  _LivingPainter(this.loop, this.accent) : super(repaint: loop);

  final Animation<double> loop;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final t = loop.value;
    final breath = 0.5 + 0.5 * math.sin(math.pi * 2 * t);
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = ui.Gradient.radial(
          Offset(size.width / 2, size.height * 0.2),
          size.width * 0.95,
          [
            accent.withValues(alpha: 0.10 + 0.08 * breath),
            accent.withValues(alpha: 0),
          ],
        ),
    );
    final band = size.width * 0.5;
    final bandCenter = -band * 0.8 + t * (size.width + band * 1.6);
    canvas
      ..save()
      ..translate(size.width / 2, size.height / 2)
      ..rotate(-0.35)
      ..translate(-size.width / 2, -size.height / 2)
      ..drawRect(
        Rect.fromLTWH(
          bandCenter - band / 2,
          -size.height,
          band,
          size.height * 3,
        ),
        Paint()
          ..shader = ui.Gradient.linear(
            Offset(bandCenter - band / 2, 0),
            Offset(bandCenter + band / 2, 0),
            [
              accent.withValues(alpha: 0),
              accent.withValues(alpha: 0.07),
              accent.withValues(alpha: 0),
            ],
            [0, 0.5, 1],
          ),
      )
      ..restore();
    paintWorldMotes(
      canvas,
      size,
      loop: t,
      color: accent,
      count: 18,
      seed: 11,
      brightness: 0.45,
    );
  }

  @override
  bool shouldRepaint(_LivingPainter oldDelegate) =>
      oldDelegate.loop != loop || oldDelegate.accent != accent;
}
