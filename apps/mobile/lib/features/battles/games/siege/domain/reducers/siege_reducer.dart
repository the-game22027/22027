import 'package:the_game/features/battles/engine/domain/models/current_round.dart';
import 'package:the_game/features/battles/engine/domain/models/round_context.dart';
import 'package:the_game/features/battles/games/siege/domain/events/siege_events.dart';
import 'package:the_game/features/battles/games/siege/domain/models/siege_cell.dart';
import 'package:the_game/features/battles/games/siege/domain/models/siege_round.dart';

/// The `SIEGE` board after [event] (`08` §25): pure, driven only by server events.
CurrentRound? applySiegeEvent(
  CurrentRound? round,
  SiegeEvent event,
  RoundContext context,
) {
  switch (event) {
    case SiegeRoundStarted():
      final totalCells = event.board.size * event.board.size;
      return SiegeRound(
        roundNo: event.roundNo,
        board: event.board,
        firstMoverId: event.firstMoverId,
        closedBy: List<String?>.filled(totalCells, siegeCellOpen),
        positions: Map<String, SiegeCoord>.of(event.positions),
        paths: {
          for (final entry in event.positions.entries) entry.key: [entry.value],
        },
        turnParticipantId: event.firstMoverId,
      );
    case SiegeTurnStarted() when round is SiegeRound:
      return round.copyWith(
        phase: SiegePhase.playing,
        turnParticipantId: event.participantId,
        turnNo: event.turnNo,
        turnDeadlineAt: event.turnDeadlineAt,
        reachable: event.reachable,
      );
    case SiegeMoved() when round is SiegeRound:
      final closedBy = List<String?>.of(round.closedBy);
      final fromIndex = event.from.indexIn(round.board.size);
      if (fromIndex >= 0 && fromIndex < closedBy.length) {
        closedBy[fromIndex] = event.participantId;
      }
      final existingPath = round.paths[event.participantId] ?? const [];
      return round.copyWith(
        closedBy: closedBy,
        positions: {...round.positions, event.participantId: event.to},
        paths: {
          ...round.paths,
          event.participantId: [...existingPath, event.to],
        },
        usedNames: [...round.usedNames, event.answer],
        lastMove: SiegeLastMove(
          turnNo: event.turnNo,
          participantId: event.participantId,
          from: event.from,
          to: event.to,
          answer: event.answer,
        ),
        lastMiss: null,
      );
    case SiegeMissed() when round is SiegeRound:
      final closedBy = List<String?>.of(round.closedBy);
      final targetIndex = event.cell.indexIn(round.board.size);
      if (targetIndex >= 0 && targetIndex < closedBy.length) {
        closedBy[targetIndex] = null;
      }
      return round.copyWith(
        closedBy: closedBy,
        lastMiss: SiegeLastMiss(
          turnNo: event.turnNo,
          participantId: event.participantId,
          cell: event.cell,
          reason: event.reason,
          text: event.text,
          usedName: event.usedName,
        ),
      );
    default:
      return round;
  }
}
