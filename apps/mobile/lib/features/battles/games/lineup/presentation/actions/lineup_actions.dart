import 'package:the_game/core/json/json_object_reader.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_command_result.dart';
import 'package:the_game/features/battles/engine/domain/ports/round_command_sender.dart';
import 'package:the_game/features/battles/engine/presentation/view_models/battle_session_view_model.dart';
import 'package:the_game/features/battles/games/lineup/domain/models/lineup_round.dart';

/// The `LINEUP` commands (`08 §14`, `WEBSOCKET.md` §3).
class LineupActions {
  const LineupActions(this._sender);

  final RoundCommandSender _sender;

  /// `lineup:answer`: a name for the XI (`08` §14.1). The server decides what it was: a starter
  /// (placed), a shown name (your one accusation) or a wrong name (a short lockout). The ack tells
  /// only you, in `data.result`.
  Future<BattleCommandResult> answer(String text) async {
    final result = await _sender.sendRoundCommand('lineup:answer', {
      'answer': {'text': text},
    });
    final round = _sender.currentRound;
    if (round is! LineupRound) return result;
    if (result case BattleCommandAccepted(:final ack)) {
      if (ack['data'] case final Map<Object?, Object?> data) {
        final reader = JsonObjectReader(data, 'lineup:answer ack');
        final answerResult = reader.readOptionalString('result');
        _sender.replaceCurrentRound(
          round.copyWith(
            yourLockedUntil: () => reader.readOptionalTimestamp('lockedUntil'),
            hasUsedYourAccusation:
                answerResult == 'ACCUSED_RIGHT' ||
                    answerResult == 'ACCUSED_WRONG'
                ? true
                : null,
          ),
        );
      }
    }
    return result;
  }
}

/// `session.lineup.…`: the game's commands on the battles session (ADR-0028).
extension LineupActionsOfSession on BattleSessionViewModel {
  LineupActions get lineup => LineupActions(this);
}
