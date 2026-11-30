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

/// The games on the play home and in the room setup, in the canvas order: only games whose
/// screens are built, so no player lands in a match they cannot see (PO, 2026-11-30). `CAREER` is
/// switched off (DEC-88).
// TODO(screens-plan phase 2): add each game back with its screens: WHO_IS_PLAYER, AUCTION, HEX,
// ONE_TWO, BRIDGE, THREAD, IMPOSTER, RADAR.
const playableGameTypes = [
  GameType.buzzer,
  GameType.grid,
  GameType.vault,
  GameType.mines,
  GameType.lineup,
  GameType.highPress,
  GameType.exclusive,
];
