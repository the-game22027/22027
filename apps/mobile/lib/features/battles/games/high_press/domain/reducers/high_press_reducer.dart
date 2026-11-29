import 'package:the_game/features/battles/engine/domain/models/current_round.dart';
import 'package:the_game/features/battles/engine/domain/models/round_context.dart';
import 'package:the_game/features/battles/games/high_press/domain/events/high_press_events.dart';
import 'package:the_game/features/battles/games/high_press/domain/models/high_press_round.dart';
import 'package:the_game/features/battles/games/high_press/domain/models/press_card.dart';

/// The `HIGH_PRESS` round after [event] (`08` §20): pure, from server events only.
CurrentRound? applyHighPressEvent(
  CurrentRound? round,
  HighPressEvent event,
  RoundContext context,
) {
  switch (event) {
    case HighPressRoundStarted():
      return HighPressRound(
        roundNo: event.roundNo,
        base: event.base,
        pots: event.pots,
        maxDepth: event.maxDepth,
        claimMinDepth: event.claimMinDepth,
        stack: [StackedPressCard(card: event.base)],
        pot: event.pot,
        turnParticipantId: event.firstTurnParticipantId,
        claimsLeft: event.claimsLeft,
        burned: event.burned,
      );
    case HighPressTurnStarted() when round is HighPressRound:
      return round.copyWith(
        phase: HighPressPhase.turn,
        turnParticipantId: event.participantId,
        turnDeadlineAt: event.turnDeadlineAt,
        pot: event.pot,
        yourCards: event.cards,
        canStack: event.canStack,
        canChallenge: event.canChallenge,
        canClaim: event.canClaim,
      );
    case HighPressCardStacked() when round is HighPressRound:
      // The stack already has this card (an event replayed after a snapshot).
      if (round.depth >= event.depth) return round;
      return _withoutTurnActions(round).copyWith(
        stack: [
          ...round.stack,
          StackedPressCard(card: event.card, addedBy: event.participantId),
        ],
        pot: event.pot,
      );
    case HighPressProofStarted() when round is HighPressRound:
      return _withoutTurnActions(round).copyWith(
        phase: HighPressPhase.proving,
        turnDeadlineAt: null,
        pot: event.pot,
        proof: HighPressProof(
          kind: event.kind,
          callerId: event.callerId,
          proverId: event.proverId,
        ),
        proveDeadlineAt: event.proveDeadlineAt,
      );
    default:
      return round;
  }
}

/// Once a card is played or a proof starts, nobody may stack, challenge or claim until the
/// server's next `press:turn` says so.
HighPressRound _withoutTurnActions(HighPressRound round) => round.copyWith(
  yourCards: const <PressCard>[],
  canStack: false,
  canChallenge: false,
  canClaim: false,
);
