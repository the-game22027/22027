import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:the_game/core/design/game_accents.dart';
import 'package:the_game/core/design/games/art/art_pen.dart';
import 'package:the_game/core/design/games/art/game_scenes.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/design/worlds/world_loop.dart';
import 'package:the_game/core/models/game_type.dart';

/// A game's animated scene (artboard `GameArt`): small on its card, large on its setup. The scene
/// covers its box like the artboard's SVG (`slice`), so a narrow card crops the sides, never the
/// middle. Nothing is ever drawn on top of it; with reduced motion it stands still.
class GameArt extends StatelessWidget {
  const GameArt({required this.gameType, super.key});

  final GameType gameType;

  static const _loop = Duration(milliseconds: 4800);

  @override
  Widget build(BuildContext context) {
    final accent = findGameAccentColor(gameType);
    return ColoredBox(
      color: NightMatchColors.pitchNight,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              accent.withValues(alpha: 0.14),
              accent.withValues(alpha: 0),
            ],
          ),
        ),
        child: WorldLoop(
          period: _loop,
          painterFor: (loop) => _GameArtPainter(gameType, accent, loop),
        ),
      ),
    );
  }
}

class _GameArtPainter extends CustomPainter {
  _GameArtPainter(this.gameType, this.accent, this.loop) : super(repaint: loop);

  final GameType gameType;
  final Color accent;
  final Animation<double> loop;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = math.max(
      size.width / ArtPen.stageWidth,
      size.height / ArtPen.stageHeight,
    );
    canvas
      ..save()
      ..clipRect(Offset.zero & size)
      ..translate(
        (size.width - ArtPen.stageWidth * scale) / 2,
        (size.height - ArtPen.stageHeight * scale) / 2,
      )
      ..scale(scale);
    final pen = ArtPen(canvas);
    findSceneOfGame(gameType)?.call(pen, loop.value, accent);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_GameArtPainter oldDelegate) =>
      oldDelegate.gameType != gameType || oldDelegate.accent != accent;
}
