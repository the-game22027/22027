import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:the_game/core/design/game_accents.dart';
import 'package:the_game/core/design/games/art/art_pen.dart';
import 'package:the_game/core/design/games/art/scene_auction.dart';
import 'package:the_game/core/design/games/art/scene_bluff.dart';
import 'package:the_game/core/design/games/art/scene_buzz.dart';
import 'package:the_game/core/design/games/art/scene_grid.dart';
import 'package:the_game/core/design/games/art/scene_hex.dart';
import 'package:the_game/core/design/games/art/scene_imposter.dart';
import 'package:the_game/core/design/games/art/scene_lineup.dart';
import 'package:the_game/core/design/games/art/scene_mines.dart';
import 'package:the_game/core/design/games/art/scene_one_two.dart';
import 'package:the_game/core/design/games/art/scene_press.dart';
import 'package:the_game/core/design/games/art/scene_radar.dart';
import 'package:the_game/core/design/games/art/scene_solo.dart';
import 'package:the_game/core/design/games/art/scene_thread.dart';
import 'package:the_game/core/design/games/art/scene_undercover.dart';
import 'package:the_game/core/design/games/art/scene_vault.dart';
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
    final paintScene = _sceneOf(gameType);
    paintScene?.call(pen, loop.value, accent);
    canvas.restore();
  }

  static void Function(ArtPen pen, double t, Color accent)? _sceneOf(
    GameType gameType,
  ) => switch (gameType) {
    GameType.buzzer => paintBuzzScene,
    GameType.grid || GameType.siege => paintGridScene,
    GameType.vault => paintVaultScene,
    GameType.mines => paintMinesScene,
    GameType.auction => paintAuctionScene,
    GameType.hex => paintHexScene,
    GameType.lineup => paintLineupScene,
    GameType.oneTwo || GameType.bridge => paintOneTwoScene,
    GameType.thread => paintThreadScene,
    GameType.imposter => paintImposterScene,
    GameType.highPress => paintPressScene,
    GameType.radar => paintRadarScene,
    GameType.exclusive => paintSoloScene,
    GameType.whoHolds => paintUndercoverScene,
    GameType.forged => paintBluffScene,
    GameType.whoIsPlayer || GameType.career || GameType.unknown => null,
  };

  @override
  bool shouldRepaint(_GameArtPainter oldDelegate) =>
      oldDelegate.gameType != gameType || oldDelegate.accent != accent;
}
