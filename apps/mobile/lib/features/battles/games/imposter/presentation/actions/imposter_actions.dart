import 'package:the_game/features/battles/engine/domain/models/battle_command_result.dart';
import 'package:the_game/features/battles/engine/domain/ports/round_command_sender.dart';
import 'package:the_game/features/battles/engine/presentation/view_models/battle_session_view_model.dart';
import 'package:the_game/features/battles/games/imposter/domain/models/imposter_round.dart';

/// The `IMPOSTER` commands (`08` §18.2, `WEBSOCKET.md` §3).
class ImposterActions {
  const ImposterActions(this._sender);

  final RoundCommandSender _sender;

  /// `imposter:clue`: your clue on your turn. The server refuses an empty or too long clue and
  /// any clue naming a player (`CLUE_NAMES_A_PLAYER`); try again within your turn.
  Future<BattleCommandResult> giveClue(String text) =>
      _sender.sendRoundCommand('imposter:clue', {'text': text});

  /// `imposter:vote`: whom you think the imposter is; changeable until the vote closes. An
  /// accepted vote becomes the round's `yourVote`, since `imposter:voted` tells everyone only
  /// that you voted.
  Future<BattleCommandResult> voteFor(String participantId) async {
    final result = await _sender.sendRoundCommand('imposter:vote', {
      'participantId': participantId,
    });
    final round = _sender.currentRound;
    if (result is BattleCommandAccepted && round is ImposterRound) {
      _sender.replaceCurrentRound(
        round.copyWith(yourVote: () => participantId),
      );
    }
    return result;
  }

  /// `imposter:guess`: a caught imposter's one last guess at the secret. The ack's
  /// `data.result` is `RIGHT` or `WRONG`.
  Future<BattleCommandResult> guessSecret(String text) =>
      _sender.sendRoundCommand('imposter:guess', {
        'answer': {'text': text},
      });
}

/// `session.imposter.…`: the game's commands on the battles session (ADR-0028).
extension ImposterActionsOfSession on BattleSessionViewModel {
  ImposterActions get imposter => ImposterActions(this);
}
