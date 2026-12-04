import 'package:the_game/features/battles/engine/domain/events/game_round_event.dart';
import 'package:the_game/features/battles/engine/domain/models/current_round.dart';
import 'package:the_game/features/battles/engine/domain/models/round_context.dart';
import 'package:the_game/features/battles/games/who_holds/domain/models/who_holds_models.dart';
import 'package:the_game/features/battles/games/who_holds/domain/reducers/who_holds_reducer.dart';

part 'who_holds_play_events.dart';

/// Every `WHO_HOLDS` server event (`WEBSOCKET.md` §4.3); applied through [applyWhoHoldsEvent].
sealed class WhoHoldsEvent extends GameRoundEvent {
  const WhoHoldsEvent({required super.serverTime, super.battleId, super.seq});

  @override
  CurrentRound? applyTo(CurrentRound? round, RoundContext context) =>
      applyWhoHoldsEvent(round, this, context);
}

class WhoHoldsRoundStarted extends WhoHoldsEvent implements GameRoundStarted {
  const WhoHoldsRoundStarted({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.phase,
    required this.pickDeadlineAt,
    required this.seats,
    this.hostParticipantId,
    this.flipMs = 5000,
    this.starAt = 15,
    this.wrongLockMs = 4000,
  });

  final int roundNo;
  final WhoHoldsPhase phase;
  final String? hostParticipantId;
  final DateTime pickDeadlineAt;
  final List<WhoHoldsSeat> seats;
  final int flipMs;
  final int starAt;
  final int wrongLockMs;
}

class WhoHoldsConditionsReceived extends WhoHoldsEvent {
  const WhoHoldsConditionsReceived({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.pending,
  });

  final int roundNo;
  final WhoHoldsPendingConditions pending;
}

class WhoHoldsSeatChanged extends WhoHoldsEvent {
  const WhoHoldsSeatChanged({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.participantId,
    required this.state,
  });

  final int roundNo;
  final String participantId;
  final WhoHoldsSeatState state;
}

class WhoHoldsCardPlaced extends WhoHoldsEvent {
  const WhoHoldsCardPlaced({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.card,
  });

  final int roundNo;
  final WhoHoldsCard card;
}

class WhoHoldsStarted extends WhoHoldsEvent {
  const WhoHoldsStarted({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.nextFlipAt,
  });

  final int roundNo;
  final DateTime nextFlipAt;
}
