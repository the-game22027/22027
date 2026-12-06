/// The games a player can learn about in the arena (artboard `PlayHome`).
library;

import 'package:the_game/core/models/game_type.dart';

/// How many players a game takes in a room (`08` §18.1): the duels exactly two, the race games
/// two or more, انفرادة three or more, the imposter four or more.
enum GameSeats { duel, twoOrMore, threeOrMore, fourOrMore }

GameSeats findGameSeats(GameType gameType) => switch (gameType) {
  GameType.vault || GameType.thread => GameSeats.twoOrMore,
  GameType.exclusive || GameType.whoHolds => GameSeats.threeOrMore,
  GameType.imposter => GameSeats.fourOrMore,
  _ => GameSeats.duel,
};

/// The games on the play home and in the room setup: only games whose screens are built, so no
/// player lands in a match they cannot see (PO, 2026-11-30). `CAREER` (DEC-88) and `WHO_IS_PLAYER`
/// (DEC-98) are switched off. Still missing their screens: BRIDGE and SIEGE (`game_screens.dart`).
const playableGameTypes = [
  GameType.buzzer,
  GameType.grid,
  GameType.vault,
  GameType.mines,
  GameType.auction,
  GameType.hex,
  GameType.lineup,
  GameType.oneTwo,
  GameType.thread,
  GameType.imposter,
  GameType.highPress,
  GameType.radar,
  GameType.exclusive,
  GameType.whoHolds,
  GameType.forged,
];
