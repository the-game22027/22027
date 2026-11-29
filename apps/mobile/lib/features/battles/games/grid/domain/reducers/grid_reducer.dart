import 'package:the_game/features/battles/engine/domain/models/current_round.dart';
import 'package:the_game/features/battles/engine/domain/models/round_context.dart';
import 'package:the_game/features/battles/games/grid/domain/events/grid_events.dart';
import 'package:the_game/features/battles/games/grid/domain/models/grid_round.dart';

/// The `GRID` round after [event] (`08 §3.2`): pure, from server events only.
CurrentRound? applyGridEvent(
  CurrentRound? round,
  GridEvent event,
  RoundContext context,
) {
  switch (event) {
    case GridRoundStarted():
      return GridRound(
        roundNo: event.roundNo,
        rows: event.rows,
        cols: event.cols,
        turnParticipantId: event.firstTurnParticipantId,
      );
    case GridTurnStarted() when round is GridRound:
      return round.copyWith(
        turnParticipantId: event.participantId,
        turnDeadlineAt: event.turnDeadlineAt,
        attemptsLeft: event.attemptsLeft,
      );
    case GridCellClaimed() when round is GridRound:
      return round.copyWith(
        cellOwners: {...round.cellOwners, event.cell: event.participantId},
        clearLastMiss: true,
      );
    case GridTurnMissed() when round is GridRound:
      return round.copyWith(lastMiss: event);
    default:
      return round;
  }
}
