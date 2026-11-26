import 'package:the_game/core/models/entity_ref.dart';
import 'package:the_game/features/battles/engine/domain/events/game_round_event.dart';
import 'package:the_game/features/battles/engine/domain/models/current_round.dart';
import 'package:the_game/features/battles/engine/domain/models/round_context.dart';
import 'package:the_game/features/battles/games/hex/domain/models/hex_round.dart';
import 'package:the_game/features/battles/games/hex/domain/reducers/hex_reducer.dart';

/// Every `HEX` event; each applies itself through [applyHexEvent].
sealed class HexEvent extends GameRoundEvent {
  const HexEvent({required super.serverTime, super.battleId, super.seq});

  @override
  CurrentRound? applyTo(CurrentRound? round, RoundContext context) =>
      applyHexEvent(round, this, context);
}

/// `round:start` of a `HEX` board (`08` §13.1).
class HexRoundStarted extends HexEvent
    implements GameRoundStartedWithFirstMover {
  const HexRoundStarted({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.size,
    required this.board,
    required this.sides,
    required this.firstPickerParticipantId,
    required this.pickDeadlineAt,
    required this.clearsLeft,
  });

  final int roundNo;

  /// Cells per row and per column.
  final int size;

  /// Each cell's letter in the viewer's language, row by row.
  final List<String> board;
  final Map<String, HexSide> sides;
  final String firstPickerParticipantId;
  final DateTime pickDeadlineAt;

  /// "شيلها" uses left per participant.
  final Map<String, int> clearsLeft;

  @override
  String get firstMoverParticipantId => firstPickerParticipantId;
}

/// `hex:turn`: whose pick it is.
class HexTurnStarted extends HexEvent {
  const HexTurnStarted({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.participantId,
    required this.pickDeadlineAt,
  });

  final int roundNo;
  final String participantId;
  final DateTime pickDeadlineAt;
}

/// `hex:race`: a cell was picked; both players race on its question.
class HexRaceStarted extends HexEvent {
  const HexRaceStarted({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.cell,
    required this.pickedBy,
    required this.wasPickedByServer,
    required this.wasCleared,
    required this.question,
    required this.letter,
    required this.answerDeadlineAt,
  });

  final int roundNo;
  final int cell;
  final String pickedBy;

  /// The picker ran out of time, so the server picked (`auto`).
  final bool wasPickedByServer;

  /// "شيلها": the cell was the opponent's and is open again.
  final bool wasCleared;
  final String question;

  /// The letter the answer must start with, in the viewer's language.
  final String letter;
  final DateTime answerDeadlineAt;
}

/// `hex:answered`: a wrong name; that player is locked out of this race until [lockedUntil].
class HexWrongAnswer extends HexEvent {
  const HexWrongAnswer({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.participantId,
    required this.lockedUntil,
    this.player,
  });

  final int roundNo;
  final String participantId;
  final DateTime lockedUntil;

  /// Only when `showWrongAnswers` is on.
  final EntityRef? player;
}

/// `hex:claimed`: a right name took the cell.
class HexCellClaimed extends HexEvent {
  const HexCellClaimed({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.cell,
    required this.participantId,
    required this.player,
    required this.rightNames,
  });

  final int roundNo;
  final int cell;
  final String participantId;
  final EntityRef player;

  /// Other right names for the viewer's letter.
  final List<EntityRef> rightNames;
}

/// `hex:expired`: nobody answered; the cell stays open.
class HexRaceExpired extends HexEvent {
  const HexRaceExpired({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.cell,
    required this.rightNames,
  });

  final int roundNo;
  final int cell;
  final List<EntityRef> rightNames;
}
