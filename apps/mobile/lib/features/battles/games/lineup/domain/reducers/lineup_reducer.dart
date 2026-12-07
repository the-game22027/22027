import 'package:the_game/features/battles/engine/domain/models/current_round.dart';
import 'package:the_game/features/battles/engine/domain/models/round_context.dart';
import 'package:the_game/features/battles/games/lineup/domain/events/lineup_events.dart';
import 'package:the_game/features/battles/games/lineup/domain/models/lineup_round.dart';

/// The `LINEUP` round after [event] (`08 §14`): pure, from server events only.
CurrentRound? applyLineupEvent(
  CurrentRound? round,
  LineupEvent event,
  RoundContext context,
) {
  switch (event) {
    case LineupRoundStarted():
      return LineupRound(
        roundNo: event.roundNo,
        title: event.title,
        teams: event.teams,
        slots: [for (final spec in event.slots) LineupSlotView(spec: spec)],
        shown: event.shown,
        pointValues: event.pointValues,
        roundDeadlineAt: event.roundDeadlineAt,
        hintsAt: event.hintsAt,
      );
    case LineupNamePlaced() when round is LineupRound:
      return round.copyWith(
        slots: [
          for (final slot in round.slots)
            slot.spec.slot == event.slot
                ? slot.place(event.player, event.participantId)
                : slot,
        ],
        letters: {...round.letters}..remove(event.slot),
        pointsByParticipant: event.points,
      );
    case LineupAccused() when round is LineupRound:
      return round.copyWith(
        pointsByParticipant: event.points,
        fake: event.isRight ? () => event.player : null,
        fakeUnmaskedBy: event.isRight ? () => event.participantId : null,
        hasUsedYourAccusation: event.participantId == context.youParticipantId
            ? true
            : null,
      );
    case LineupHintsGiven() when round is LineupRound:
      return round.copyWith(letters: event.letters);
    default:
      return round;
  }
}
