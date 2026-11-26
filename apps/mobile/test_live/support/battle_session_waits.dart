import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import '../live_backend.dart';
import 'game_types.dart';

/// Waits until the player's battle session satisfies [isReached].
Future<BattleSessionState> waitForBattleSession(
  LivePlayer player,
  bool Function(BattleSessionState session) isReached, {
  Duration timeout = const Duration(seconds: 30),
}) {
  final current = player.read(battleSessionProvider);
  if (isReached(current)) return Future.value(current);
  final reached = Completer<BattleSessionState>();
  final subscription = player.container.listen(battleSessionProvider, (
    _,
    session,
  ) {
    if (isReached(session) && !reached.isCompleted) reached.complete(session);
  });
  return reached.future
      .timeout(
        timeout,
        onTimeout: () => fail(
          'the battle session did not reach the expected state in '
          '${timeout.inSeconds} s',
        ),
      )
      .whenComplete(subscription.close);
}

/// A finished battle leaves no queue ticket and no battle on the server. The battle row is
/// closed right after `battle:completed`, so this polls for a few seconds.
Future<void> expectPlayerToBeIdle(LivePlayer player) async {
  final repository = player.read(playStateRepositoryProvider);
  late PlayState playState;
  for (var attempt = 0; attempt < 10; attempt++) {
    playState = await repository.fetchPlayState();
    if (playState.isIdle) return;
    await Future<void>.delayed(const Duration(milliseconds: 500));
  }
  fail(
    'play-state is not idle: battle ${playState.battleId} '
    '(${playState.battleStatus}), ticket ${playState.queuedTicket?.ticketId}',
  );
}
