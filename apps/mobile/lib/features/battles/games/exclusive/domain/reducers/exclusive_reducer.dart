import 'package:the_game/features/battles/engine/domain/models/current_round.dart';
import 'package:the_game/features/battles/engine/domain/models/round_context.dart';
import 'package:the_game/features/battles/games/exclusive/domain/events/exclusive_events.dart';
import 'package:the_game/features/battles/games/exclusive/domain/models/exclusive_round.dart';

/// The `EXCLUSIVE` round after [event] (`08 §23`): pure, from server events only. An event of
/// another round than the current one is ignored.
CurrentRound? applyExclusiveEvent(
  CurrentRound? round,
  ExclusiveEvent event,
  RoundContext context,
) {
  switch (event) {
    case ExclusiveRoundStarted():
      return ExclusiveRound(
        roundNo: event.roundNo,
        captainId: event.captainId,
        order: event.order,
        lists: event.lists,
        pickDeadlineAt: event.pickDeadlineAt,
      );
    case ExclusiveListPicked() when _isCurrent(round, event.roundNo):
      return (round as ExclusiveRound).copyWith(
        phase: ExclusivePhase.writing,
        picked: event.picked,
      );
    case ExclusiveProgressed() when _isCurrent(round, event.roundNo):
      final current = round as ExclusiveRound;
      return current.copyWith(
        progressByParticipant: {
          ...current.progressByParticipant,
          event.participantId: event.progress,
        },
      );
    default:
      return round;
  }
}

bool _isCurrent(CurrentRound? round, int roundNo) =>
    round is ExclusiveRound && round.roundNo == roundNo;
