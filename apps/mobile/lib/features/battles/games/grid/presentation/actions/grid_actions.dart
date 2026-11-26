import 'package:the_game/features/battles/engine/domain/models/battle_command_result.dart';
import 'package:the_game/features/battles/engine/domain/ports/round_command_sender.dart';
import 'package:the_game/features/battles/engine/presentation/view_models/battle_session_view_model.dart';
import 'package:the_game/features/battles/games/grid/domain/models/grid_round.dart';

/// The `GRID` commands (`08 §3.2`, `WEBSOCKET.md` §3).
class GridActions {
  const GridActions(this._sender);

  final RoundCommandSender _sender;

  Future<BattleCommandResult> claimCell(GridCell cell, String text) =>
      _sender.sendRoundCommand('grid:claim', {
        'cell': {'row': cell.row, 'col': cell.col},
        'answer': {'text': text},
      });

  Future<BattleCommandResult> skipTurn() =>
      _sender.sendRoundCommand('grid:skip', const {});
}

/// `session.grid.…`: the game's commands on the battles session (ADR-0028).
extension GridActionsOfSession on BattleSessionViewModel {
  GridActions get grid => GridActions(this);
}
