import 'package:the_game/core/models/entity_ref.dart';
import 'package:the_game/features/battles/engine/domain/models/current_round.dart';
import 'package:the_game/features/battles/engine/domain/models/round_context.dart';
import 'package:the_game/features/battles/games/one_two/domain/events/one_two_events.dart';
import 'package:the_game/features/battles/games/one_two/domain/models/one_two_round.dart';

/// The `ONE_TWO` round after [event] (`08 §15`): pure, from server events only.
CurrentRound? applyOneTwoEvent(
  CurrentRound? round,
  OneTwoEvent event,
  RoundContext context,
) {
  switch (event) {
    case OneTwoRoundStarted():
      // Names are burned for the whole battle (`08` §15.1 step 10): keep the earlier rallies' ones.
      final earlier = round is OneTwoRound ? round.burned : const <EntityRef>[];
      return OneTwoRound(
        roundNo: event.roundNo,
        seed: event.seed,
        ball: event.seed,
        passerId: event.passerId,
        phase: OneTwoPhase.picking,
        burned: [...earlier, event.seed],
      );
    case OneTwoOffered() when round is OneTwoRound:
      return round.copyWith(
        ball: event.ball,
        passerId: event.passerId,
        phase: OneTwoPhase.picking,
        offer: event.passTypes,
        passType: () => null,
        deadline: () => event.pickDeadlineAt,
        isPassRandom: false,
      );
    case OneTwoPassed() when round is OneTwoRound:
      return round.copyWith(
        phase: OneTwoPhase.answering,
        offer: const [],
        passType: () => event.passType,
        deadline: () => event.answerDeadlineAt,
        isPassRandom: event.isRandom,
      );
    case OneTwoReturned() when round is OneTwoRound:
      return round.copyWith(
        ball: event.entity,
        passerId: event.participantId,
        chain: [
          ...round.chain,
          OneTwoReturn(
            entity: event.entity,
            passType: event.passType,
            returnedBy: event.participantId,
            evidence: event.evidence,
          ),
        ],
        burned: [...round.burned, event.entity],
      );
    case OneTwoMissed() when round is OneTwoRound:
      return round.copyWith(
        phase: OneTwoPhase.closed,
        deadline: () => null,
        missReason: () => event.reason,
        missedParticipantId: event.participantId,
        missedEntity: event.entity,
      );
    default:
      return round;
  }
}
