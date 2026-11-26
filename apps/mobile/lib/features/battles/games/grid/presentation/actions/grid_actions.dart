import 'package:the_game/features/battles/engine/domain/models/battle_command_result.dart';
import 'package:the_game/features/battles/engine/domain/ports/round_command_sender.dart';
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
