import 'package:the_game/features/battles/engine/domain/models/battle_command_result.dart';
import 'package:the_game/features/battles/engine/domain/ports/round_command_sender.dart';
import 'package:the_game/features/battles/engine/presentation/view_models/battle_session_view_model.dart';

/// The `BRIDGE` commands (`08 §16`, `WEBSOCKET.md` §3).
class BridgeActions {
  const BridgeActions(this._sender);

  final RoundCommandSender _sender;

  /// `bridge:pick`: the player on turn picks an open line of the board (`08` §16.1). The server
  /// refuses a drawn line (`LINE_TAKEN`) or one off the board (`INVALID_LINE`).
  Future<BattleCommandResult> pickLine(int line) =>
      _sender.sendRoundCommand('bridge:pick', {'line': line});

  /// `bridge:answer`: the one try for the picked line: a player who scored against both clubs. The
  /// ack's `data.result` is `RIGHT`, `WRONG` or `USED`; everyone sees the line in `bridge:drawn`.
  Future<BattleCommandResult> answer(String text) =>
      _sender.sendRoundCommand('bridge:answer', {
        'answer': {'text': text},
      });
}

/// `session.bridge.…`: the game's commands on the battles session (ADR-0028).
extension BridgeActionsOfSession on BattleSessionViewModel {
  BridgeActions get bridge => BridgeActions(this);
}
