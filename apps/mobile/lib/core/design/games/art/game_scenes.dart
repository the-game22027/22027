import 'dart:ui';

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
import 'package:the_game/core/models/game_type.dart';

/// Draws one game's scene on the 390 × 200 stage at loop time `t` (0 to 1).
typedef GameScene = void Function(ArtPen pen, double t, Color accent);

/// The scene a game shows on its card and setup (artboard `GameArt`); null for a game with none.
GameScene? findSceneOfGame(GameType gameType) => switch (gameType) {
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
