import 'package:the_game/features/battles/engine/domain/models/current_round.dart';
import 'package:the_game/features/battles/engine/domain/models/round_context.dart';
import 'package:the_game/features/battles/games/hex/domain/events/hex_events.dart';
import 'package:the_game/features/battles/games/hex/domain/models/hex_race_outcome.dart';
import 'package:the_game/features/battles/games/hex/domain/models/hex_round.dart';

/// The `HEX` round after [event] (`08 §13`): pure, from server events only.
CurrentRound? applyHexEvent(
  CurrentRound? round,
  HexEvent event,
  RoundContext context,
) {
  switch (event) {
    case HexRoundStarted():
      return HexRound(
        roundNo: event.roundNo,
        size: event.size,
        board: event.board,
        owners: List<String?>.filled(event.board.length, null),
        sides: event.sides,
        phase: HexPhase.picking,
        turnParticipantId: event.firstPickerParticipantId,
        deadline: event.pickDeadlineAt,
        clearsLeft: event.clearsLeft,
      );
    case HexTurnStarted() when round is HexRound:
      return round.copyWith(
        phase: HexPhase.picking,
        turnParticipantId: event.participantId,
        deadline: event.pickDeadlineAt,
        racingCell: () => null,
        question: () => null,
        letter: () => null,
        lockedUntil: const {},
      );
    case HexRaceStarted() when round is HexRound:
      final owners = [...round.owners];
      if (event.wasCleared) owners[event.cell] = null;
      return round.copyWith(
        owners: owners,
        phase: HexPhase.racing,
        turnParticipantId: event.pickedBy,
        deadline: event.answerDeadlineAt,
        clearsLeft: event.wasCleared
            ? {
                ...round.clearsLeft,
                event.pickedBy: (round.clearsLeft[event.pickedBy] ?? 1) - 1,
              }
            : null,
        racingCell: () => event.cell,
        question: () => event.question,
        letter: () => event.letter,
        lockedUntil: const {},
        wasRaceCleared: event.wasCleared,
        wasRacePickedByServer: event.wasPickedByServer,
        picks: round.picks + 1,
      );
    case HexWrongAnswer() when round is HexRound:
      return round.copyWith(
        lockedUntil: {
          ...round.lockedUntil,
          event.participantId: event.lockedUntil,
        },
      );
    case HexCellClaimed() when round is HexRound:
      final owners = [...round.owners];
      owners[event.cell] = event.participantId;
      return round.copyWith(
        owners: owners,
        racingCell: () => null,
        lastRightNames: event.rightNames,
        lastRace: HexRaceOutcome(
          cell: event.cell,
          question: round.question ?? '',
          winnerId: event.participantId,
          player: event.player,
        ),
      );
    case HexRaceExpired() when round is HexRound:
      return round.copyWith(
        racingCell: () => null,
        lastRightNames: event.rightNames,
        lastRace: HexRaceOutcome(
          cell: event.cell,
          question: round.question ?? '',
        ),
      );
    default:
      return round;
  }
}
