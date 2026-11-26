import 'package:the_game/features/battles/engine/domain/models/battle_command_result.dart';
import 'package:the_game/features/battles/engine/domain/ports/round_command_sender.dart';
import 'package:the_game/features/battles/engine/presentation/view_models/battle_session_view_model.dart';

/// The `ONE_TWO` commands (`08 §15`, `WEBSOCKET.md` §3).
class OneTwoActions {
  const OneTwoActions(this._sender);

  final RoundCommandSender _sender;

  /// `oneTwo:pass`: the passer picks one of the offered pass types for the receiver (`08` §15.1).
  /// The server refuses a type it did not offer (`NOT_OFFERED`).
  Future<BattleCommandResult> pass(String passType) =>
      _sender.sendRoundCommand('oneTwo:pass', {'passType': passType});

  /// `oneTwo:answer`: the receiver's one try. The ack's `data.result` is `RETURNED`, `WRONG` or
  /// `BURNED`; everyone learns the outcome from `oneTwo:returned` or `oneTwo:missed`.
  Future<BattleCommandResult> answer(String text) =>
      _sender.sendRoundCommand('oneTwo:answer', {
        'answer': {'text': text},
      });
}

/// `session.oneTwo.…`: the game's commands on the battles session (ADR-0028).
extension OneTwoActionsOfSession on BattleSessionViewModel {
  OneTwoActions get oneTwo => OneTwoActions(this);
}
