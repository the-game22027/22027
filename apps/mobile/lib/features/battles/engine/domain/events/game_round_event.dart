import 'package:the_game/features/battles/engine/domain/events/battle_server_event.dart';
import 'package:the_game/features/battles/engine/domain/models/current_round.dart';
import 'package:the_game/features/battles/engine/domain/models/round_context.dart';

/// An event of one game's round. The engine hands it the current round and keeps whatever it
/// returns, so each game's rules stay in its own module (ADR-0028).
abstract class GameRoundEvent extends BattleServerEvent {
  const GameRoundEvent({required super.serverTime, super.battleId, super.seq});

  /// The round after this event; [round] itself when the event changes nothing.
  CurrentRound? applyTo(CurrentRound? round, RoundContext context);
}

/// A game's `round:start`, implemented next to the game's own event base class. Besides the new
/// round, the engine leaves rock-paper-scissors and marks the battle in progress.
abstract interface class GameRoundStarted implements GameRoundEvent {}

/// A `round:start` that also names who moves first in the round (the rock-paper-scissors
/// winner or the next seat); the engine keeps it on the battle.
abstract interface class GameRoundStartedWithFirstMover
    implements GameRoundStarted {
  String get firstMoverParticipantId;
}
