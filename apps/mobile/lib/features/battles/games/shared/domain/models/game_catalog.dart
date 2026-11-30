/// The games a player can learn about in the arena (artboard `PlayHome`).
library;

import 'package:the_game/core/models/game_type.dart';

/// How many players a game takes in a room (`08` §18.1): the duels exactly two, the race games
/// two or more, انفرادة three or more, the imposter four or more.
enum GameSeats { duel, twoOrMore, threeOrMore, fourOrMore }

GameSeats findGameSeats(GameType gameType) => switch (gameType) {
  GameType.vault || GameType.thread => GameSeats.twoOrMore,
  GameType.exclusive => GameSeats.threeOrMore,
  GameType.imposter => GameSeats.fourOrMore,
  _ => GameSeats.duel,
};

/// The games on the play home, in the canvas order. `CAREER` is switched off (DEC-88).
// TODO(N12): add `RADAR` here when its screens are merged (انفرادة is in: its backend and screens are).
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
  GameType.exclusive,
];
