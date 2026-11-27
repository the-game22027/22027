/// The games a player can learn about in the arena (artboard `PlayHome`).
library;

import 'package:the_game/core/models/game_type.dart';

/// How many players a game takes in a room (`08` §18.1): the duels exactly two, the race games
/// two or more, the imposter four or more.
enum GameSeats { duel, twoOrMore, fourOrMore }

GameSeats findGameSeats(GameType gameType) => switch (gameType) {
  GameType.vault || GameType.thread => GameSeats.twoOrMore,
  GameType.imposter => GameSeats.fourOrMore,
  _ => GameSeats.duel,
};

/// The games on the play home, in the canvas order. `CAREER` is switched off (DEC-88).
const playableGameTypes = [
  GameType.buzzer,
  GameType.whoIsPlayer,
  GameType.grid,
  GameType.vault,
  GameType.mines,
  GameType.auction,
  GameType.hex,
  GameType.lineup,
  GameType.oneTwo,
  GameType.bridge,
  GameType.thread,
  GameType.highPress,
  GameType.imposter,
];
