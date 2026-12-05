import 'package:the_game/features/battles/engine/domain/models/battle_command_result.dart';
import 'package:the_game/features/battles/engine/domain/ports/round_command_sender.dart';
import 'package:the_game/features/battles/engine/presentation/view_models/battle_session_view_model.dart';
import 'package:the_game/features/battles/games/siege/domain/models/siege_cell.dart';

/// The `SIEGE` command (`08` §25.5, `WEBSOCKET.md` §3).
class SiegeActions {
  const SiegeActions(this._sender);

  final RoundCommandSender _sender;

  /// Moves to [cell] by naming a player who fits its rule. Refusals (`NOT_YOUR_TURN`,
  /// `CELL_NOT_REACHABLE`, `EMPTY_ANSWER`, `ANSWER_WINDOW_CLOSED`) do not spend the turn.
  Future<BattleCommandResult> move(SiegeCoord cell, String text) =>
      _sender.sendRoundCommand('siege:move', {
        'cell': {'row': cell.row, 'col': cell.col},
        'answer': {'text': text},
      });
}

/// `session.siege.…`: the game's commands on the battles session (ADR-0028).
extension SiegeActionsOfSession on BattleSessionViewModel {
  SiegeActions get siege => SiegeActions(this);
}
