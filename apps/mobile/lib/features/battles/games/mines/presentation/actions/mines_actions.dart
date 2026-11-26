import 'package:the_game/core/json/json_object_reader.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_command_result.dart';
import 'package:the_game/features/battles/engine/domain/ports/round_command_sender.dart';
import 'package:the_game/features/battles/engine/presentation/view_models/battle_session_view_model.dart';
import 'package:the_game/features/battles/games/mines/domain/models/mines_round.dart';

/// The `MINES` commands (`08` §10, `WEBSOCKET.md` §3).
class MinesActions {
  const MinesActions(this._sender);

  final RoundCommandSender _sender;

  /// `mines:bury`: buries one mine in secret (`08` §10.1). The ack carries your mines so far,
  /// which only you ever see; a name outside the category uses one of your wrong tries.
  Future<BattleCommandResult> bury(String text) async {
    final result = await _sender.sendRoundCommand('mines:bury', {
      'answer': {'text': text},
    });
    final round = _sender.currentRound;
    if (round is! MinesRound) return result;
    final MinesRound? updated = switch (result) {
      BattleCommandAccepted(:final ack) => switch (ack['data']) {
        final Map<Object?, Object?> data => () {
          final reader = JsonObjectReader(data, 'mines:bury ack');
          return round.copyWith(
            yourMines: readMines(reader.readObjectList('mines')),
            wrongTriesLeft: reader.readInt('wrongTriesLeft'),
          );
        }(),
        _ => null,
      },
      BattleCommandRejected(code: 'NOT_IN_CATEGORY')
          when round.wrongTriesLeft != null =>
        round.copyWith(wrongTriesLeft: round.wrongTriesLeft! - 1),
      _ => null,
    };
    if (updated != null) _sender.replaceCurrentRound(updated);
    return result;
  }

  /// `mines:answer`: your turn's name. The outcome arrives as `mines:answered`; your own live
  /// mine comes back as `OWN_MINE` and the turn goes on.
  Future<BattleCommandResult> answer(String text) =>
      _sender.sendRoundCommand('mines:answer', {
        'answer': {'text': text},
      });

  /// `mines:scan`: asks the detector whether a name is the other player's mine. The answer
  /// arrives in your copy of `mines:scanned`.
  Future<BattleCommandResult> scan(String text) =>
      _sender.sendRoundCommand('mines:scan', {
        'answer': {'text': text},
      });
}

/// `session.mines.…`: the game's commands on the battles session (ADR-0028).
extension MinesActionsOfSession on BattleSessionViewModel {
  MinesActions get mines => MinesActions(this);
}
