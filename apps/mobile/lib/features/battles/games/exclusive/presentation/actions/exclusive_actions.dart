import 'package:the_game/core/json/json_object_reader.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_command_result.dart';
import 'package:the_game/features/battles/engine/domain/ports/round_command_sender.dart';
import 'package:the_game/features/battles/engine/presentation/view_models/battle_session_view_model.dart';
import 'package:the_game/features/battles/games/exclusive/domain/models/exclusive_parts.dart';
import 'package:the_game/features/battles/games/exclusive/domain/models/exclusive_round.dart';

/// The `EXCLUSIVE` commands (`08` §23.3, `WEBSOCKET.md` §3). Nothing is judged before the
/// reveal: an accepted write, clear or read only returns your own slots as typed.
class ExclusiveActions {
  const ExclusiveActions(this._sender);

  final RoundCommandSender _sender;

  /// `exclusive:pick`: the captain's list, 0..2.
  Future<BattleCommandResult> pickList(int list) =>
      _sender.sendRoundCommand('exclusive:pick', {'list': list});

  /// `exclusive:write`: sets or replaces [slot] with a name.
  Future<BattleCommandResult> writeName(int slot, String text) =>
      _sendAndKeepEntries('exclusive:write', {
        'slot': slot,
        'answer': {'text': text},
      });

  /// `exclusive:clear`: empties [slot], a read too, which gives the read back.
  Future<BattleCommandResult> clearSlot(int slot) =>
      _sendAndKeepEntries('exclusive:clear', {'slot': slot});

  /// `exclusive:read` («قريتك»): a guess at a name [targetId] wrote; it takes the read slot.
  Future<BattleCommandResult> readFriend(String targetId, String text) =>
      _sendAndKeepEntries('exclusive:read', {
        'targetId': targetId,
        'answer': {'text': text},
      });

  /// `exclusive:lock`: hand in early; it cannot be undone. An accepted lock shows as yours at
  /// once, since `exclusive:progress` may arrive after the ack.
  Future<BattleCommandResult> lockEntries() async {
    final result = await _sender.sendRoundCommand('exclusive:lock', {});
    final round = _sender.currentRound;
    if (result is BattleCommandAccepted && round is ExclusiveRound) {
      final you = _sender.youParticipantId;
      _sender.replaceCurrentRound(
        round.copyWith(
          progressByParticipant: {
            ...round.progressByParticipant,
            you: ExclusiveProgress(
              filled: round.progressOf(you).filled,
              isLocked: true,
            ),
          },
        ),
      );
    }
    return result;
  }

  Future<BattleCommandResult> _sendAndKeepEntries(
    String event,
    Map<String, Object?> fields,
  ) async {
    final result = await _sender.sendRoundCommand(event, fields);
    final round = _sender.currentRound;
    if (result is! BattleCommandAccepted || round is! ExclusiveRound) {
      return result;
    }
    if (result.ack['data'] case final Map<Object?, Object?> data) {
      final reader = JsonObjectReader(data, '$event ack');
      _sender.replaceCurrentRound(
        round.copyWith(
          entries: readExclusiveEntries(reader.readObjectList('entries')),
        ),
      );
    }
    return result;
  }
}

/// `session.exclusive.…`: the game's commands on the battles session (ADR-0028).
extension ExclusiveActionsOfSession on BattleSessionViewModel {
  ExclusiveActions get exclusive => ExclusiveActions(this);
}
