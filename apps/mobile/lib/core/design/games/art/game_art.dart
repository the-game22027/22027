import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:the_game/core/design/game_accents.dart';
import 'package:the_game/core/design/games/art/art_pen.dart';
import 'package:the_game/core/design/games/art/game_scenes.dart';
import 'package:the_game/core/design/games/kinetic/kinetic_scripts.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/design/worlds/world_loop.dart';
import 'package:the_game/core/models/game_type.dart';

/// A game's animated scene (artboard `GameArt`), or its word playing the game where it has a
/// script (`kinetic/`): small on its card, large on its setup. The scene
/// covers its box like the artboard's SVG (`slice`), so a narrow card crops the sides, never the
/// middle. Nothing is ever drawn on top of it; with reduced motion it stands still.
class GameArt extends StatelessWidget {
  const GameArt({required this.gameType, this.hasGround = true, super.key});

  final GameType gameType;

  /// False when the scene is part of a screen's background: no night box of its own, so it melts
  /// into the world behind it.
  final bool hasGround;

  static const _loop = Duration(milliseconds: 4800);

  /// A game whose word plays it (`kinetic/`) loops a little faster: it rests, plays once, rests.
  static const _wordLoop = Duration(milliseconds: 4000);

  @override
  Widget build(BuildContext context) {
    final accent = findGameAccentColor(gameType);
    final scene = findKineticScriptOfGame(gameType) == null
        ? WorldLoop(
            period: _loop,
            painterFor: (loop) => _GameArtPainter(gameType, accent, loop),
          )
        : WorldLoop(
            period: _wordLoop,
            painterFor: (loop) =>
                buildKineticWordPainterOfGame(gameType, loop)!,
          );
    if (!hasGround) return scene;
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
        child: scene,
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
