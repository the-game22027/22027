import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/battles/engine/data/parsers/battle_snapshot_reader.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/domain/reducers/battle_reducer.dart';
import 'package:the_game/features/battles/games/reveal/domain/models/reveal_round.dart';

import '../../support/battle_fixtures.dart';
import '../../support/battle_state_helpers.dart';

void main() {
  test('a snapshot replaces the live state and clears the resync flag', () {
    final waiting = applyBattleEvent(
      foundBattle(),
      event('round:clue', 9, {'roundNo': 1, 'index': 2, 'clue': 'x'}),
    );
    expect(waiting.needsResync, isTrue);

    final state = applyBattleSnapshot(waiting, {
      'status': 'IN_PROGRESS',
      'gameType': 'BUZZER',
      'mode': 'MATCHMAKING',
      'players': [humanPlayerJson, botPlayerJson],
      'currentRound': {
        'roundNo': 1,
        'phase': 'REVEALING',
        'stepCount': 3,
        'revealedClues': ['first', 'second'],
        'buzzHolder': null,
        'lockedOut': ['p-bot'],
        'deadlines': {
          'answerDeadlineAt': null,
          'nextClueAt': '2026-11-12T10:00:20.000Z',
        },
      },
      'rounds': <Object>[],
      'scores': [
        {'participantId': 'p-human', 'score': 0},
        {'participantId': 'p-bot', 'score': 0},
      ],
      'seq': 9,
    });

    final round = state.currentRound! as RevealRound;
    expect(state.needsResync, isFalse);
    expect(state.lastSeq, 9);
    expect(state.phase, BattlePhase.inProgress);
    expect(round.revealedClues, ['first', 'second']);
    expect(round.lockedOutParticipantIds, {'p-bot'});
    expect(round.answerKind, isNull, reason: 'a snapshot has no answer kind');

    // Events continue right after the snapshot's seq.
    final next = applyBattleEvent(
      state,
      event('round:clue', 10, {'roundNo': 1, 'index': 3, 'clue': 'third'}),
    );
    expect((next.currentRound! as RevealRound).revealedClues, hasLength(3));
  });
}
