import 'package:flutter_test/flutter_test.dart';

import '../support/battle_fixtures.dart';
import '../support/battle_state_helpers.dart';
import '../support/battle_types.dart';

void main() {
  test('a repeated seq is ignored', () {
    final started = event('battle:started', 2, {
      'startedAt': '2026-11-12T10:00:03.000Z',
      'players': [humanPlayerJson, botPlayerJson],
    });
    final clue = event('round:start', 3, {
      'roundNo': 1,
      'gameType': 'BUZZER',
      'answerKind': 'PLAYER',
      'stepCount': 3,
    });

    final state = applyAll(foundBattle(), [started, clue, clue, started]);

    expect(state.lastSeq, 3);
    expect(state.needsResync, isFalse);
  });

  test('a gap asks for a resync and ignores events until the snapshot', () {
    final state = applyAll(foundBattle(), [
      event('round:start', 3, {
        'roundNo': 1,
        'gameType': 'BUZZER',
        'answerKind': 'PLAYER',
        'stepCount': 3,
      }),
      event('battle:started', 2, {
        'startedAt': '2026-11-12T10:00:03.000Z',
        'players': [humanPlayerJson, botPlayerJson],
      }),
    ]);

    expect(state.needsResync, isTrue);
    expect(state.lastSeq, 1);
    expect(state.phase, BattlePhase.waitingReady);
  });

  test('completion, forfeits and other battles', () {
    final state = applyAll(foundBattle(), [
      event('player:forfeited', 2, {
        'participantId': 'p-bot',
        'reason': 'NOT_READY',
      }),
      event('battle:completed', 3, {
        'endReason': 'FORFEIT',
        'you': {'placement': 1, 'outcome': 'WIN', 'score': 0},
        'placements': [
          {'participantId': 'p-human', 'placement': 1, 'score': 0},
          {'participantId': 'p-bot', 'placement': 2, 'score': 0},
        ],
        'pointsPending': false,
      }),
    ]);
    final otherBattle = parseBattleServerEvent('round:clue', {
      ...battleEnvelope('round:clue', 4, {
        'roundNo': 1,
        'index': 1,
        'clue': 'x',
      }),
      'battleId': 'another-battle',
    });

    expect(state.findPlayer('p-bot')?.hasForfeited, isTrue);
    expect(state.phase, BattlePhase.completed);
    expect(state.isFinished, isTrue);
    expect(state.completion?.yourOutcome, BattleOutcome.win);
    expect(applyBattleEvent(state, otherBattle), same(state));
  });
}
