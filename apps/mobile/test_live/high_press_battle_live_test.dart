// HIGH_PRESS battles against the bot on the local backend (08 §20): rock-paper-scissors for the
// first turn, cards stacked turn by turn, then a challenge or a claim and one proof per round.
// Without published HIGH_PRESS rounds (bundle dev-0016) the server answers NO_CONTENT and the test
// is reported as skipped. Run by hand, see README.md.
@Tags(['live'])
library;

import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/core/models/game_type.dart';

import 'live_backend.dart';
import 'live_battle.dart';
import 'support/battle_completion_checks.dart';
import 'support/battle_session_waits.dart';
import 'support/game_types.dart';

void main() {
  setUpAll(stopUnlessLiveBackendIsReachable);

  test(
    'a HIGH_PRESS battle against the bot: stacks, a challenge or a claim, proofs to the end',
    () async {
      final player = await signInFreshLivePlayer('high-press');
      final run = LiveBattleRun(player, GameType.highPress);
      if (!await _startUnlessNoHighPressContent(run)) return;

      final result = await run.waitUntilFinished(
        timeout: const Duration(minutes: 8),
      );

      expectBattleCompletedWithPlacements(run, result);
      _expectEveryRoundClosedByTheServer(run, result);
      await expectPlayerToBeIdle(player);
      // ignore: avoid_print
      print(
        '${run.summarize(result)}, stacked ${run.moves.highPress.stackedCards}, '
        'proofs ${run.moves.highPress.proofKinds.map((kind) => kind.name)}, '
        'my proof results ${run.moves.highPress.proofResults}',
      );
    },
    timeout: const Timeout(Duration(minutes: 9)),
  );
}

/// False, with the test marked skipped, when the bank has no published HIGH_PRESS rounds.
Future<bool> _startUnlessNoHighPressContent(LiveBattleRun run) async {
  try {
    await run.start();
  } on TestFailure catch (failure) {
    if (!(failure.message?.contains('NO_CONTENT') ?? false)) rethrow;
    markTestSkipped('no HIGH_PRESS content: the server answered NO_CONTENT');
    return false;
  }
  return true;
}

/// Rock-paper-scissors chose the first turn, this device stacked at least one card, and every
/// proof's result the server acked is one of the three the contract names.
void _expectEveryRoundClosedByTheServer(
  LiveBattleRun run,
  BattleSessionState result,
) {
  final moves = run.moves.highPress;
  expect(run.moves.firstMover.results, isNotEmpty);
  expect(result.battle!.firstMoverParticipantId, isNotNull);
  expect(moves.stackedCards, greaterThan(0), reason: 'no card was stacked');
  for (final proofResult in moves.proofResults) {
    expect(['RIGHT', 'WRONG', 'BURNED'], contains(proofResult));
  }
}
