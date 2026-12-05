/// What the room setup screen needs to know about a game: how many rounds the server plays by
/// default and roughly how long a round takes. The server stays the judge: a list it does not
/// accept comes back as `INVALID_SEGMENTS`.
// TODO(DEC-59): these mirror `config/battles.dev.json` (`gameTypes.*.roundCount`, `rooms.*`);
// replace them with a config endpoint when the backend exposes one.
library;

import 'package:the_game/core/models/game_type.dart';

const maxRoomSegments = 5;
const maxRoundsMultiplier = 2;
const maxRoomTopics = 5;

class GameRoundLimits {
  const GameRoundLimits({
    required this.officialRounds,
    required this.secondsPerRound,
    this.playsAlone = false,
  });

  /// The rounds a game plays when the host does not change them.
  final int officialRounds;

  /// Rough, only for the "about N minutes" line.
  final int secondsPerRound;

  /// True for an open-ended room game that cannot share a room with other games (`08` §24).
  final bool playsAlone;

  int get maxRounds => playsAlone ? 1 : officialRounds * maxRoundsMultiplier;
}

GameRoundLimits findRoundLimits(GameType gameType) => switch (gameType) {
  GameType.buzzer => const GameRoundLimits(
    officialRounds: 5,
    secondsPerRound: 40,
  ),
  GameType.whoIsPlayer || GameType.career => const GameRoundLimits(
    officialRounds: 5,
    secondsPerRound: 45,
  ),
  GameType.grid => const GameRoundLimits(
    officialRounds: 3,
    secondsPerRound: 120,
  ),
  GameType.vault => const GameRoundLimits(
    officialRounds: 5,
    secondsPerRound: 60,
  ),
  GameType.mines => const GameRoundLimits(
    officialRounds: 1,
    secondsPerRound: 180,
  ),
  GameType.auction => const GameRoundLimits(
    officialRounds: 7,
    secondsPerRound: 60,
  ),
  GameType.hex => const GameRoundLimits(
    officialRounds: 1,
    secondsPerRound: 240,
  ),
  GameType.lineup => const GameRoundLimits(
    officialRounds: 3,
    secondsPerRound: 60,
  ),
  GameType.oneTwo => const GameRoundLimits(
    officialRounds: 7,
    secondsPerRound: 60,
  ),
  GameType.bridge => const GameRoundLimits(
    officialRounds: 1,
    secondsPerRound: 270,
  ),
  GameType.thread => const GameRoundLimits(
    officialRounds: 3,
    secondsPerRound: 150,
  ),
  GameType.highPress => const GameRoundLimits(
    officialRounds: 3,
    secondsPerRound: 90,
  ),
  GameType.radar => const GameRoundLimits(
    officialRounds: 3,
    secondsPerRound: 90,
  ),
  GameType.exclusive => const GameRoundLimits(
    officialRounds: 5,
    secondsPerRound: 45,
  ),
  GameType.whoHolds => const GameRoundLimits(
    officialRounds: 1,
    secondsPerRound: 600,
    playsAlone: true,
  ),
  GameType.forged => const GameRoundLimits(
    officialRounds: 3,
    secondsPerRound: 70,
  ),
  GameType.siege => const GameRoundLimits(
    officialRounds: 1,
    secondsPerRound: 300,
  ),
  GameType.imposter => const GameRoundLimits(
    officialRounds: 6,
    secondsPerRound: 120,
  ),
  GameType.unknown => const GameRoundLimits(
    officialRounds: 5,
    secondsPerRound: 60,
  ),
};
