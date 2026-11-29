/// One game's part of a live run (`LiveBattleRun`): it plays that game's rounds the way a
/// player would and counts what the test checks afterwards. It never knows an answer; the
/// server judges every move.
library;

import '../live_backend.dart';
import '../support/game_types.dart';

/// What a game's moves may use from the run.
abstract interface class LiveMoveContext {
  LivePlayer get player;
  BattleSessionViewModel get controller;
  BattleSessionState get session;

  /// Events, moves and phase changes in order; printed when the test fails.
  List<String> get log;

  /// False once this device only watches (after a takeover, or in teardown).
  bool get isMoving;

  /// Connected, and not inside a socket drop the run made on purpose.
  bool get isSocketUp;
}

abstract class LiveGameMoves {
  LiveGameMoves(this.context);

  final LiveMoveContext context;

  BattleSessionViewModel get controller => context.controller;

  /// Makes this game's move in [battle] if it has one now; any other round is ignored.
  Future<void> play(BattleState battle);

  /// Counts the events of this game that the test checks afterwards.
  void record(BattleServerEvent event) {}
}

/// A guess that is probably wrong, so wrong answers and misses are exercised too.
const liveGuess = 'Messi';

/// Names typed with no idea of the category: MINES burying (most are refused as
/// `NOT_IN_CATEGORY`, the server buries the rest at the deadline) and AUCTION proofs and steals.
const liveNameGuesses = [
  'Messi',
  'Zidane',
  'Pele',
  'Maradona',
  'Ronaldo',
  'Henry',
];
