import 'package:the_game/features/battles/games/lineup/domain/models/lineup_point_values.dart';

/// What the dev config makes each move worth (`config/battles.dev.json`).
const lineupPointValues = LineupPointValues(
  correct: 1,
  captain: 2,
  accuseRight: 3,
  accuseWrong: -2,
);

/// `pointValues` as the server sends it.
const lineupPointValuesJson = {
  'correct': 1,
  'captain': 2,
  'accuseRight': 3,
  'accuseWrong': -2,
};
