import '../support/describe_battle.dart';
import '../support/game_types.dart';
import 'live_game_moves.dart';

/// GRID: claims a free cell on every other turn and skips on the rest, so both commands run.
class GridMoves extends LiveGameMoves {
  GridMoves(super.context);

  final _playedTurns = <DateTime>{};

  @override
  Future<void> play(BattleState battle) async {
    final round = battle.currentRound;
    if (round is! GridRound) return;
    final turnDeadlineAt = round.turnDeadlineAt;
    if (round.turnParticipantId != battle.youParticipantId ||
        turnDeadlineAt == null ||
        !_playedTurns.add(turnDeadlineAt)) {
      return;
    }
    final freeCell = _findFirstFreeCell(round);
    if (freeCell != null && _playedTurns.length.isOdd) {
      final claim = await controller.grid.claimCell(freeCell, liveGuess);
      context.log.add(
        'claim (${freeCell.row},${freeCell.col}) round ${round.roundNo}: '
        '${describeCommandResult(claim)}',
      );
      if (claim is BattleCommandAccepted) return;
    }
    final skip = await controller.grid.skipTurn();
    context.log.add(
      'skip round ${round.roundNo}: ${describeCommandResult(skip)}',
    );
  }
}

GridCell? _findFirstFreeCell(GridRound round) {
  for (var row = 0; row < round.rows.length; row++) {
    for (var col = 0; col < round.cols.length; col++) {
      final cell = GridCell(row: row, col: col);
      if (!round.cellOwners.containsKey(cell)) return cell;
    }
  }
  return null;
}
