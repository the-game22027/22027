import 'package:the_game/features/battles/engine/domain/models/battle_command_result.dart';
import 'package:the_game/features/battles/engine/domain/ports/round_command_sender.dart';
import 'package:the_game/features/battles/engine/presentation/view_models/battle_session_view_model.dart';

/// The `HEX` commands (`08 §13`, `WEBSOCKET.md` §3).
class HexActions {
  const HexActions(this._sender);

  final RoundCommandSender _sender;

  /// `hex:pick`: the player on turn picks an open cell (`08` §13.1). With [clear], an opponent's cell
  /// goes back to open and is raced at once ("شيلها", once per battle).
  Future<BattleCommandResult> pickCell(int cell, {bool clear = false}) =>
      _sender.sendRoundCommand('hex:pick', {
        'cell': cell,
        if (clear) 'clear': true,
      });

  /// `hex:answer`: a name during the race. It must start with the cell's letter in your language;
  /// a right name with another first letter is refused `WRONG_LETTER` without a lockout.
  Future<BattleCommandResult> answer(String text) =>
      _sender.sendRoundCommand('hex:answer', {
        'answer': {'text': text},
      });
}

/// `session.hex.…`: the game's commands on the battles session (ADR-0028).
extension HexActionsOfSession on BattleSessionViewModel {
  HexActions get hex => HexActions(this);
}
