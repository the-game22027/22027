import 'package:flutter/widgets.dart';
import 'package:the_game/core/design/game_accents.dart';
import 'package:the_game/core/design/icons/world_arts.dart';
import 'package:the_game/core/design/worlds/living_game_world.dart';
import 'package:the_game/core/models/game_type.dart';

/// The world each game plays on.
/// The imposter-less stand-ins are the canvas's: who-is-the-player uses the stadium and the bridge
/// the pitch, until they get a world of their own.
WorldArts findWorldOfGame(GameType gameType) => switch (gameType) {
  GameType.buzzer => WorldArts.studio,
  GameType.whoIsPlayer => WorldArts.stadium,
  GameType.grid || GameType.siege => WorldArts.tacticsBoard,
  GameType.vault => WorldArts.vault,
  GameType.mines => WorldArts.minefield,
  GameType.auction => WorldArts.auctionHall,
  GameType.hex => WorldArts.hexField,
  GameType.lineup => WorldArts.dressingRoom,
  GameType.oneTwo => WorldArts.rallyPitch,
  GameType.bridge => WorldArts.pitch,
  GameType.thread => WorldArts.threadLine,
  GameType.highPress => WorldArts.highPress,
  GameType.imposter ||
  GameType.radar ||
  GameType.exclusive ||
  GameType.whoHolds ||
  GameType.forged ||
  GameType.career ||
  GameType.unknown => WorldArts.spotlight,
};

/// The game's own world, alive, behind a screen that is about the game but not its round (the
/// setup, rock-paper-scissors). The chalk boards are drawn very faint, so the tactics board is lifted
/// more than the others.
Widget buildLivingWorldOfGame(GameType gameType) {
  final world = findWorldOfGame(gameType);
  return LivingGameWorld(
    art: world,
    accent: findGameAccentColor(gameType),
    artLift: world == WorldArts.tacticsBoard ? 4 : 1.8,
  );
}
