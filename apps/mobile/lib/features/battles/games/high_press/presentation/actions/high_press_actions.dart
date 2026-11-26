import 'package:the_game/features/battles/engine/domain/models/battle_command_result.dart';
import 'package:the_game/features/battles/engine/domain/ports/round_command_sender.dart';
import 'package:the_game/features/battles/engine/presentation/view_models/battle_session_view_model.dart';

/// The `HIGH_PRESS` commands (`08 §20`, `WEBSOCKET.md` §3).
class HighPressActions {
  const HighPressActions(this._sender);

  final RoundCommandSender _sender;

  /// `press:stack`: the player on turn adds one of the cards dealt in their `press:turn`
  /// (`08` §20.1). The server refuses any other card (`CARD_NOT_DEALT`).
  Future<BattleCommandResult> stack(String cardId) =>
      _sender.sendRoundCommand('press:stack', {'cardId': cardId});

  /// `press:challenge`: «أثبت!» on the other player's last card; they must prove the stack.
  Future<BattleCommandResult> challenge() =>
      _sender.sendRoundCommand('press:challenge', {});

  /// `press:claim`: the player on turn proves the stack themselves, once per round.
  Future<BattleCommandResult> claim() =>
      _sender.sendRoundCommand('press:claim', {});

  /// `press:prove`: the prover's one try, a player who fits every card. The ack's `data.result`
  /// is `RIGHT`, `WRONG` or `BURNED` (named in an earlier proof); `round:result` follows either way.
  Future<BattleCommandResult> prove(String text) =>
      _sender.sendRoundCommand('press:prove', {
        'answer': {'text': text},
      });
}

/// `session.highPress.…`: the game's commands on the battles session (ADR-0028).
extension HighPressActionsOfSession on BattleSessionViewModel {
  HighPressActions get highPress => HighPressActions(this);
}
