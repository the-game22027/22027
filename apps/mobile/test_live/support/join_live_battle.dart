import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/core/models/game_type.dart';

import '../moves/live_game_moves.dart';
import 'battle_session_waits.dart';
import 'describe_battle.dart';
import 'game_types.dart';

/// Connects, joins matchmaking for [gameType], waits for the bot and marks ready. Returns the
/// new battle; a refused join or a server error fails the test.
Future<BattleState> joinLiveBattleAndMarkReady(
  LiveMoveContext run,
  GameType gameType,
) async {
  final controller = run.controller..connect();
  await waitForBattleSession(
    run.player,
    (session) => session.connection == BattleSocketStatus.connected,
  );
  final join = await controller.joinMatchmaking(gameType);
  run.log.add('join: ${describeCommandResult(join)}');
  if (join is BattleCommandRejected) {
    fail('matchmaking:join was refused: ${join.code}');
  }
  final found = await waitForBattleSession(
    run.player,
    (session) => session.battle != null || session.lastServerError != null,
  );
  final error = found.lastServerError;
  if (error != null) fail('server error ${error.code}: ${error.message}');
  run.log.add('ready: ${describeCommandResult(await controller.markReady())}');
  return found.battle!;
}
