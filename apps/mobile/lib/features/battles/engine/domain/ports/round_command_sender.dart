import 'package:the_game/features/battles/engine/domain/models/battle_command_result.dart';
import 'package:the_game/features/battles/engine/domain/models/current_round.dart';

/// How a game's actions reach the server and the round state (ADR-0028), without knowing the
/// socket or the session.
abstract interface class RoundCommandSender {
  /// Sends [event] with the current round's number added to [fields]; refused with `NO_ROUND`
  /// when no round is running.
  Future<BattleCommandResult> sendRoundCommand(
    String event,
    Map<String, Object?> fields,
  );

  /// Who you are in this battle, to tell your own data from everyone's.
  String get youParticipantId;

  /// The round now, after the command's await (it may have changed meanwhile).
  CurrentRound? get currentRound;

  /// Shows what an accepted command changed when the server does not send it back as an event
  /// (for example your own vote). Ignored once the battle is gone.
  void replaceCurrentRound(CurrentRound round);
}
