import 'package:the_game/core/json/json_object_reader.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_command_result.dart';
import 'package:the_game/features/battles/engine/domain/ports/round_command_sender.dart';
import 'package:the_game/features/battles/engine/presentation/view_models/battle_session_view_model.dart';
import 'package:the_game/features/battles/games/vault/domain/models/vault_round.dart';

/// The `VAULT` commands (`08 §12`, `WEBSOCKET.md` §3).
class VaultActions {
  const VaultActions(this._sender);

  final RoundCommandSender _sender;

  /// `vault:try`: all slot answers in question order (`08` §12.1). A wrong try's ack tells only
  /// you, with when you may try again; the others see your try count only.
  Future<BattleCommandResult> tryAnswers(List<int> answers) async {
    final result = await _sender.sendRoundCommand('vault:try', {
      'answers': answers,
    });
    final round = _sender.currentRound;
    if (round is! VaultRound) return result;
    if (result case BattleCommandAccepted(:final ack)) {
      if (ack['data'] case final Map<Object?, Object?> data) {
        final reader = JsonObjectReader(data, 'vault:try ack');
        _sender.replaceCurrentRound(
          round.copyWith(
            yourLockedUntil: () => reader.readOptionalTimestamp('lockedUntil'),
            triesByParticipant: {
              ...round.triesByParticipant,
              _sender.youParticipantId: reader.readInt('tries'),
            },
          ),
        );
      }
    }
    return result;
  }
}

/// `session.vault.…`: the game's commands on the battles session (ADR-0028).
extension VaultActionsOfSession on BattleSessionViewModel {
  VaultActions get vault => VaultActions(this);
}
