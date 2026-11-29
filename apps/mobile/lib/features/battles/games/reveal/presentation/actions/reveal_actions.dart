import 'package:the_game/features/battles/engine/domain/models/battle_command_result.dart';
import 'package:the_game/features/battles/engine/domain/ports/round_command_sender.dart';
import 'package:the_game/features/battles/engine/presentation/view_models/battle_session_view_model.dart';

/// The `BUZZER, WHO_IS_PLAYER and CAREER` commands (`08 §3.1`, `WEBSOCKET.md` §3).
class RevealActions {
  const RevealActions(this._sender);

  final RoundCommandSender _sender;

  Future<BattleCommandResult> buzz() =>
      _sender.sendRoundCommand('round:buzz', const {});

  /// Sends what the player typed. The server judges it, typos included (ADR-0021); a blank
  /// answer comes back as `EMPTY_ANSWER`, the verdict arrives as an event.
  Future<BattleCommandResult> answerWithText(String text) =>
      _sender.sendRoundCommand('round:answer', {
        'answer': {'text': text},
      });

  Future<BattleCommandResult> answerWithNumber(num number) =>
      _sender.sendRoundCommand('round:answer', {
        'answer': {'number': number},
      });
}

/// `session.reveal.…`: the game's commands on the battles session (ADR-0028).
extension RevealActionsOfSession on BattleSessionViewModel {
  RevealActions get reveal => RevealActions(this);
}
