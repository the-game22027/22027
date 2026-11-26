import 'package:the_game/features/battles/engine/domain/models/battle_command_result.dart';
import 'package:the_game/features/battles/engine/domain/ports/round_command_sender.dart';

/// The `THREAD` commands (`08 §17`, `WEBSOCKET.md` §3).
class ThreadActions {
  const ThreadActions(this._sender);

  final RoundCommandSender _sender;

  /// `thread:answer`: an answer to your current [room] (`08` §17.1). The ack's `data.result` is
  /// `RIGHT` or `WRONG` with `lockedUntil`; your next room arrives in `thread:progress`.
  Future<BattleCommandResult> answer(int room, String text) =>
      _sender.sendRoundCommand('thread:answer', {
        'room': room,
        'answer': {'text': text},
      });

  /// `thread:jump`: once per thread, swap [room]'s question for its jump question (the ack's
  /// `data.question`); a right answer skips two rooms.
  Future<BattleCommandResult> jump(int room) =>
      _sender.sendRoundCommand('thread:jump', {'room': room});
}
