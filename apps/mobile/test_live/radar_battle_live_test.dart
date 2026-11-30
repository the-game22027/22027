// RADAR battles against the bot on the local backend (08 §22): each player hides one of three
// dealt players, then both hunt at once, typing names and reading six tiles per guess; the bot's
// readings come as colours only. One full battle, and one whose socket drops in the middle of a
// hunt (battle:resync). Needs bundle dev-0017 imported and published; without RADAR rounds the
// server answers NO_CONTENT and the tests are reported as skipped. Run by hand, see README.md.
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
    'a RADAR battle against the bot: hide, hunt with readings and a scout, to the end',
    () async {
      final player = await signInFreshLivePlayer('radar');
      final run = LiveBattleRun(player, GameType.radar);
      if (!await _startUnlessNoRadarContent(run)) return;

      final result = await run.waitUntilFinished(
        timeout: const Duration(minutes: 8),
      );

      expectBattleCompletedWithPlacements(run, result);
      _expectEveryReadingAsTheContractSays(run);
      _expectEveryRevealReadable(result.battle!);
      await expectPlayerToBeIdle(player);
      final moves = run.moves.radar;
      // ignore: avoid_print
      print(
        '${run.summarize(result)}, hid ${moves.hiddenCards}, '
        'my readings ${moves.ownReadings.length}, '
        'rival colours ${moves.rivalReadings.length}, '
        'scouts ${moves.scoutsUsed}, '
        'guess outcomes ${moves.guessOutcomes.map((o) => o.name)}',
      );
    },
    timeout: const Timeout(Duration(minutes: 9)),
  );

  test(
    'a RADAR hunt survives a dropped socket: the resync keeps the readings and the hunt clock',
    () async {
      final player = await signInFreshLivePlayer('radar-resync');
      final run = LiveBattleRun(
        player,
        GameType.radar,
        dropSocketWhen: (battle) {
          final round = battle.currentRound;
          return round is RadarRound &&
              round.phase == RadarPhase.hunting &&
              round.guessesOf(battle.youParticipantId).isNotEmpty;
        },
        socketDownFor: const Duration(seconds: 2),
      );
      if (!await _startUnlessNoRadarContent(run)) return;

      final result = await run.waitUntilFinished(
        timeout: const Duration(minutes: 8),
      );

      expect(run.resyncAfterReconnect, isA<BattleCommandAccepted>());
      final restored = run.stateAfterReconnect!;
      final round = restored.currentRound;
      expect(restored.phase, BattlePhase.inProgress);
      expect(restored.needsResync, isFalse);
      expect(round, isA<RadarRound>(), reason: 'the snapshot has the round');
      final hunt = round! as RadarRound;
      expect(hunt.phase, RadarPhase.hunting);
      expect(hunt.huntDeadlineAt, isNotNull);
      expect(
        hunt.guessesOf(restored.youParticipantId),
        isNotEmpty,
        reason: 'the readings sent before the drop are back',
      );
      expect(hunt.hidden, isNotNull, reason: 'the card you hid is back');
      expect(run.connectCount, 2);
      expectBattleCompletedWithPlacements(run, result);
      await expectPlayerToBeIdle(player);
      // ignore: avoid_print
      print(run.summarize(result));
    },
    timeout: const Timeout(Duration(minutes: 9)),
  );
}

/// False, with the test marked skipped, when the bank has no published RADAR rounds.
Future<bool> _startUnlessNoRadarContent(LiveBattleRun run) async {
  try {
    await run.start();
  } on TestFailure catch (failure) {
    if (!(failure.message?.contains('NO_CONTENT') ?? false)) rethrow;
    markTestSkipped('no RADAR content: the server answered NO_CONTENT');
    return false;
  }
  return true;
}

/// Your readings have a name, six tiles and values; the rival's have six colours and nothing
/// else (DEC-93 a); a guess the server judged is one of the contract's results.
void _expectEveryReadingAsTheContractSays(LiveBattleRun run) {
  final moves = run.moves.radar;
  expect(moves.hiddenCards, greaterThan(0), reason: 'no card was hidden');
  expect(moves.ownReadings, isNotEmpty, reason: 'no reading came back');
  for (final reading in moves.ownReadings) {
    expect(reading.entity, isNotNull);
    expect(reading.tiles, hasLength(6));
    expect(reading.tiles.every((tile) => tile.value != null), isTrue);
  }
  for (final reading in moves.rivalReadings) {
    expect(reading.entity, isNull, reason: 'the rival\'s guess has no name');
    expect(reading.tiles, hasLength(6));
    expect(
      reading.tiles.every((tile) => tile.value == null && tile.arrow == null),
      isTrue,
      reason: 'the rival\'s tiles are colours only',
    );
  }
  expect(
    moves.guessOutcomes.every(
      (outcome) => outcome != RadarGuessOutcome.refused,
    ),
    isTrue,
    reason: '${moves.guessOutcomes.map((o) => o.name)}',
  );
  if (moves.scoutsUsed > 0) expect(moves.lastScout, isNotNull);
}

/// Every finished round has a reveal the app can read: the two hidden players and the readings.
void _expectEveryRevealReadable(BattleState battle) {
  for (final ended in battle.finishedRounds) {
    final reveal = tryReadRadarReveal(ended);
    expect(reveal, isNotNull, reason: 'round ${ended.roundNo}');
    expect(reveal!.hidden, hasLength(2));
    expect(reveal.bestHits.keys, hasLength(2));
  }
}
