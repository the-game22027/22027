import 'package:flutter/widgets.dart';
import 'package:the_game/core/design/game_accents.dart';
import 'package:the_game/core/design/icons/world_art.dart';
import 'package:the_game/core/design/icons/world_arts.dart';
import 'package:the_game/core/design/worlds/living_game_world.dart';
import 'package:the_game/core/models/game_type.dart';

/// The world each game plays on (artboard `PlayHomeNext`): the card shows the same art as the game.
/// The imposter-less stand-ins are the canvas's: who-is-the-player uses the stadium and the bridge
/// the pitch, until they get a world of their own.
WorldArts findWorldOfGame(GameType gameType) => switch (gameType) {
  GameType.buzzer => WorldArts.studio,
  GameType.whoIsPlayer => WorldArts.stadium,
  GameType.grid => WorldArts.tacticsBoard,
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

/// A window on a game's world: the world is drawn at the card's width and shifted up so the card
/// shows its middle, where the props are (the artboard scales the world and moves it up 120).
class GameCardWorld extends StatelessWidget {
  const GameCardWorld({
    required this.gameType,
    required this.height,
    super.key,
  });

  final GameType gameType;
  final double height;

  static const _shiftUp = 120.0;

  @override
  Widget build(BuildContext context) {
    final world = findWorldOfGame(gameType);
    return ExcludeSemantics(
      child: ClipRect(
        child: SizedBox(
          height: height,
          width: double.infinity,
          child: ColoredBox(
            color: world.baseColor,
            child: LayoutBuilder(
              builder: (context, box) => OverflowBox(
                alignment: Alignment.topCenter,
                minHeight: 0,
                maxHeight: double.infinity,
                child: Transform.translate(
                  offset: const Offset(0, -_shiftUp),
                  child: SizedBox(
                    width: box.maxWidth,
                    height: box.maxWidth * 844 / 390,
                    child: WorldArt(world),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
