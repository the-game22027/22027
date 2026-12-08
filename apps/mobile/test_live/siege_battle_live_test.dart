// SIEGE battle against the bot on the local backend running dev-0019:
// rock-paper-scissors decides who starts (08 §9.1), then alternating 5×5 board turns
// until one player is trapped (08 §25). Run by hand, see test_live/README.md.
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
    'a SIEGE battle against the bot plays RPS and turns on dev-0019 to TRAPPED',
    () async {
      final player = await signInFreshLivePlayer('siege');
      final run = LiveBattleRun(player, GameType.siege);
      final found = await run.start();

      final result = await run.waitUntilFinished();

      expectBattleCompletedWithPlacements(run, result);
      expect(found.gameType, GameType.siege);
      expect(run.moves.firstMover.results, isNotEmpty);
      expect(run.moves.siege.turns, isNotEmpty);
      expect(
        run.moves.siege.moves.length + run.moves.siege.misses.length,
        greaterThan(0),
      );
      final roundEnded = run.moves.siege.roundEnds.single;
      final reveal = tryReadSiegeReveal(roundEnded);
      expect(reveal, isNotNull);
      expect(reveal!.outcome, SiegeOutcome.trapped);
      expect(reveal.trappedId, isNotNull);
      expect(reveal.closedBy, hasLength(25));
      await expectPlayerToBeIdle(player);
      // ignore: avoid_print
      print(run.summarize(result));
    },
    timeout: const Timeout(Duration(minutes: 6)),
  );
}
