import 'package:the_game/features/battles/engine/domain/models/current_round.dart';
import 'package:the_game/features/battles/engine/domain/models/round_context.dart';
import 'package:the_game/features/battles/games/forged/domain/events/forged_events.dart';
import 'package:the_game/features/battles/games/forged/domain/models/forged_round.dart';

/// The `FORGED` round after [event] (`08` §26): pure, from server events only.
CurrentRound? applyForgedEvent(
  CurrentRound? round,
  ForgedEvent event,
  RoundContext context,
) {
  switch (event) {
    case ForgedRoundStarted():
      return ForgedRound(
        roundNo: event.roundNo,
        cleanBluffsLeft: event.cleanBluffsLeft,
        lensesLeft: event.lensesLeft,
        pointValues: event.pointValues,
      );
    case ForgedForgeOpened() when round is ForgedRound:
      return round.copyWith(
        forgeCard: event.card,
        forgeableSlotIds: event.forgeableSlotIds,
        forgeDeadlineAt: event.forgeDeadlineAt,
      );
    case ForgedProgressed() when round is ForgedRound:
      // A tick of the forge phase that arrives after the investigation opened changes nothing.
      if (event.phase != round.phase) return round;
      return round.copyWith(doneParticipantIds: event.doneParticipantIds);
    case ForgedInvestigateOpened() when round is ForgedRound:
      return round.copyWith(
        phase: ForgedPhase.investigate,
        investigateCard: event.card,
        investigateDeadlineAt: event.investigateDeadlineAt,
        doneParticipantIds: const {},
      );
    default:
      return round;
  }
}
