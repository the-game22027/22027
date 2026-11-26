import 'package:the_game/core/models/entity_ref.dart';
import 'package:the_game/features/battles/engine/domain/events/game_round_event.dart';
import 'package:the_game/features/battles/engine/domain/models/current_round.dart';
import 'package:the_game/features/battles/engine/domain/models/round_context.dart';
import 'package:the_game/features/battles/games/high_press/domain/models/press_card.dart';
import 'package:the_game/features/battles/games/high_press/domain/reducers/high_press_reducer.dart';

/// Every `HIGH_PRESS` event; each applies itself through [applyHighPressEvent].
sealed class HighPressEvent extends GameRoundEvent {
  const HighPressEvent({required super.serverTime, super.battleId, super.seq});

  @override
  CurrentRound? applyTo(CurrentRound? round, RoundContext context) =>
      applyHighPressEvent(round, this, context);
}

/// `round:start` of a `HIGH_PRESS` round (`08` §20.1): the [base] card, the pot ladder and the
/// names already burned earlier in the battle. Round 1's first turn is the rock-paper-scissors
/// winner; later rounds alternate.
class HighPressRoundStarted extends HighPressEvent
    implements GameRoundStartedWithFirstMover {
  const HighPressRoundStarted({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.base,
    required this.pots,
    required this.pot,
    required this.maxDepth,
    required this.claimMinDepth,
    required this.claimsLeft,
    required this.burned,
    required this.firstTurnParticipantId,
  });

  final int roundNo;
  final PressCard base;

  /// `pots[depth - 1]` is the pot at that depth.
  final List<int> pots;
  final int pot;
  final int maxDepth;
  final int claimMinDepth;
  final Map<String, int> claimsLeft;
  final List<EntityRef> burned;
  final String firstTurnParticipantId;

  @override
  String get firstMoverParticipantId => firstTurnParticipantId;
}

/// `press:turn`: [participantId] is on turn until [turnDeadlineAt]. Only their copy carries
/// [cards] (`08` §20.3); everyone else gets an empty list.
class HighPressTurnStarted extends HighPressEvent {
  const HighPressTurnStarted({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.participantId,
    required this.depth,
    required this.pot,
    required this.canStack,
    required this.canChallenge,
    required this.canClaim,
    required this.turnDeadlineAt,
    this.cards = const [],
  });

  final int roundNo;
  final String participantId;
  final int depth;
  final int pot;
  final bool canStack;
  final bool canChallenge;
  final bool canClaim;
  final DateTime turnDeadlineAt;
  final List<PressCard> cards;
}

/// `press:stacked`: [participantId] added [card]; the stack is [depth] cards and the pot [pot].
class HighPressCardStacked extends HighPressEvent {
  const HighPressCardStacked({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.participantId,
    required this.card,
    required this.depth,
    required this.pot,
  });

  final int roundNo;
  final String participantId;
  final PressCard card;
  final int depth;
  final int pot;
}

/// `press:prove-started`: [proverId] must name one player who fits every card by
/// [proveDeadlineAt]. Nobody else acts until the proof closes the round.
class HighPressProofStarted extends HighPressEvent {
  const HighPressProofStarted({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.kind,
    required this.callerId,
    required this.proverId,
    required this.pot,
    required this.proveDeadlineAt,
  });

  final int roundNo;
  final PressProofKind kind;
  final String callerId;
  final String proverId;
  final int pot;
  final DateTime proveDeadlineAt;
}
