import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

import '../live_battle.dart';
import 'game_types.dart';

/// Checks shared by every run that should end normally.
void expectBattleCompletedWithPlacements(
  LiveBattleRun run,
  BattleSessionState result,
) {
  final error = result.lastServerError;
  expect(
    error,
    isNull,
    reason: 'server error ${error?.code}: ${error?.message}',
  );
  expect(
    run.player.unreadableEvents,
    isEmpty,
    reason: 'events the app could not read',
  );
  final battle = result.battle!;
  expect(battle.gameType, run.gameType);
  expect(battle.phase, BattlePhase.completed);
  expect(battle.needsResync, isFalse);
  expect(battle.completion!.endReason, 'COMPLETED');
  expect(battle.completion!.placements, hasLength(battle.players.length));
  expect(battle.completion!.yourPoints, isNotNull);
  for (final round in battle.finishedRounds) {
    expect(round.questionId, isNotEmpty, reason: 'round ${round.roundNo}');
  }
  if (!run.hasDroppedSocket) {
    expect(run.seqGaps, isEmpty, reason: 'seq gaps in a normal run');
    final roundCount = battle.publicConfig['roundCount']! as int;
    final targetScore = battle.publicConfig['targetScore'] as int?;
    if (targetScore == null) {
      expect(
        battle.finishedRounds,
        hasLength(roundCount),
        reason: 'every round of the config was played',
      );
    } else {
      // First to targetScore (AUCTION): it ends there or after the last round.
      final bestScore = battle.scores.values.fold(0, max);
      expect(
        battle.finishedRounds.length == roundCount || bestScore >= targetScore,
        isTrue,
        reason:
            '${battle.finishedRounds.length} of $roundCount rounds, '
            'best score $bestScore of $targetScore',
      );
    }
  }
}
