import 'package:the_game/core/models/entity_ref.dart';
import 'package:the_game/features/battles/engine/domain/models/current_round.dart';
import 'package:the_game/features/battles/games/grid/domain/events/grid_events.dart';

/// A grid cell; `row` and `col` go from 0 to 2.
class GridCell {
  const GridCell({required this.row, required this.col});

  final int row;
  final int col;

  @override
  bool operator ==(Object other) =>
      other is GridCell && other.row == row && other.col == col;

  @override
  int get hashCode => Object.hash(row, col);
}

enum GridCriterionKind { club, nationality, competitionWon, unknown }

class GridCriterion {
  const GridCriterion({required this.kind, required this.entity});

  final GridCriterionKind kind;
  final EntityRef entity;
}

/// A `GRID` round: a 3×3 board claimed turn by turn.
class GridRound extends CurrentRound {
  const GridRound({
    required int roundNo,
    required this.rows,
    required this.cols,
    this.cellOwners = const {},
    this.turnParticipantId,
    this.turnDeadlineAt,
    this.attemptsLeft,
    this.lastMiss,
  }) : super(roundNo);

  final List<GridCriterion> rows;
  final List<GridCriterion> cols;

  /// Claimed cells and who claimed them.
  final Map<GridCell, String> cellOwners;
  final String? turnParticipantId;
  final DateTime? turnDeadlineAt;
  final int? attemptsLeft;
  final GridTurnMissed? lastMiss;

  GridRound copyWith({
    Map<GridCell, String>? cellOwners,
    String? turnParticipantId,
    DateTime? turnDeadlineAt,
    int? attemptsLeft,
    GridTurnMissed? lastMiss,
    bool clearLastMiss = false,
  }) => GridRound(
    roundNo: roundNo,
    rows: rows,
    cols: cols,
    cellOwners: cellOwners ?? this.cellOwners,
    turnParticipantId: turnParticipantId ?? this.turnParticipantId,
    turnDeadlineAt: turnDeadlineAt ?? this.turnDeadlineAt,
    attemptsLeft: attemptsLeft ?? this.attemptsLeft,
    lastMiss: clearLastMiss ? null : (lastMiss ?? this.lastMiss),
  );
}
