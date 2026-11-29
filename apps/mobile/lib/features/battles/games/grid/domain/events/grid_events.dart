import 'package:the_game/core/models/entity_ref.dart';
import 'package:the_game/features/battles/engine/domain/events/game_round_event.dart';
import 'package:the_game/features/battles/engine/domain/models/current_round.dart';
import 'package:the_game/features/battles/engine/domain/models/round_context.dart';
import 'package:the_game/features/battles/games/grid/domain/models/grid_round.dart';
import 'package:the_game/features/battles/games/grid/domain/reducers/grid_reducer.dart';

/// Every `GRID` event; each applies itself through [applyGridEvent].
sealed class GridEvent extends GameRoundEvent {
  const GridEvent({required super.serverTime, super.battleId, super.seq});

  @override
  CurrentRound? applyTo(CurrentRound? round, RoundContext context) =>
      applyGridEvent(round, this, context);
}

/// `round:start` of a `GRID` round.
class GridRoundStarted extends GridEvent
    implements GameRoundStartedWithFirstMover {
  const GridRoundStarted({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.rows,
    required this.cols,
    required this.firstTurnParticipantId,
  });

  final int roundNo;
  final List<GridCriterion> rows;
  final List<GridCriterion> cols;
  final String firstTurnParticipantId;

  @override
  String get firstMoverParticipantId => firstTurnParticipantId;
}

class GridTurnStarted extends GridEvent {
  const GridTurnStarted({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.participantId,
    required this.turnDeadlineAt,
    required this.attemptsLeft,
  });

  final int roundNo;
  final String participantId;
  final DateTime turnDeadlineAt;
  final int attemptsLeft;
}

class GridCellClaimed extends GridEvent {
  const GridCellClaimed({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.cell,
    required this.participantId,
    required this.player,
  });

  final int roundNo;
  final GridCell cell;
  final String participantId;
  final EntityRef player;
}

class GridTurnMissed extends GridEvent {
  const GridTurnMissed({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.participantId,
    required this.hasTimedOut,
    required this.wasSkipped,
    this.cell,
    this.answer,
  });

  final int roundNo;
  final GridCell? cell;
  final String participantId;
  final EntityRef? answer;
  final bool hasTimedOut;
  final bool wasSkipped;
}
