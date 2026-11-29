import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/features/battles/battles_providers.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_command_result.dart';
import 'package:the_game/features/battles/engine/domain/ports/battle_socket_connection.dart';
import 'package:the_game/features/battles/engine/presentation/view_models/battle_session_state.dart';
import 'package:uuid/uuid.dart';

/// How every part of the session sends a command: a fresh `clientMsgId` always, the battle id
/// for battle commands, and the round number for round commands (`WEBSOCKET.md` §3).
mixin SessionCommandSending on Notifier<BattleSessionState> {
  final _uuid = const Uuid();

  BattleSocketConnection get socketConnection =>
      ref.read(battleSocketConnectionProvider);

  /// A command outside any battle (matchmaking, rooms).
  Future<BattleCommandResult> sendSessionCommand(
    String event,
    Map<String, Object?> fields,
  ) => socketConnection.sendCommand(event, {
    'clientMsgId': _uuid.v4(),
    ...fields,
  });

  /// A command of the current battle; refused with `NO_BATTLE` outside one.
  Future<BattleCommandResult> sendBattleCommand(
    String event, [
    Map<String, Object?> fields = const {},
  ]) {
    final battle = state.battle;
    if (battle == null) {
      return Future.value(const BattleCommandRejected('NO_BATTLE'));
    }
    return sendSessionCommand(event, {'battleId': battle.battleId, ...fields});
  }

  /// A command of the current round; refused with `NO_ROUND` outside one.
  Future<BattleCommandResult> sendRoundCommand(
    String event,
    Map<String, Object?> fields,
  ) {
    final round = state.battle?.currentRound;
    if (round == null) {
      return Future.value(const BattleCommandRejected('NO_ROUND'));
    }
    return sendBattleCommand(event, {'roundNo': round.roundNo, ...fields});
  }
}
