import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/domain/reducers/battle_reducer.dart';
import 'package:the_game/features/battles/games/reveal/domain/models/reveal_round.dart';

import '../../support/battle_fixtures.dart';
import '../../support/battle_state_helpers.dart';

void main() {
  test('a reveal round: clues, a wrong buzz, a resume, a result', () {
    final state = applyAll(foundBattle(), [
      event('battle:started', 2, {
        'startedAt': '2026-11-12T10:00:03.000Z',
        'players': [humanPlayerJson, botPlayerJson],
      }),
      event('round:start', 3, {
        'roundNo': 1,
        'gameType': 'BUZZER',
        'answerKind': 'PLAYER',
        'stepCount': 3,
      }),
      event('round:clue', 4, {
        'roundNo': 1,
        'index': 1,
        'clue': 'first',
        'nextClueAt': '2026-11-12T10:00:08.000Z',
        'pointsIfCorrect': 14,
      }),
      event('round:buzzed', 5, {
        'roundNo': 1,
        'participantId': 'p-bot',
        'answerDeadlineAt': '2026-11-12T10:00:12.000Z',
      }),
    ]);

    final buzzed = state.currentRound! as RevealRound;
    expect(state.phase, BattlePhase.inProgress);
    expect(buzzed.answerKind?.code, 'PLAYER');
    expect(buzzed.revealedClues, ['first']);
    expect(buzzed.pointsIfCorrect, 14, reason: 'the value is the server\'s');
    expect(buzzed.buzzHolderParticipantId, 'p-bot');
    expect(buzzed.nextClueAt, isNull, reason: 'the reveal pauses on a buzz');

    final afterWrong = applyAll(state, [
      event('round:wrong', 6, {
        'roundNo': 1,
        'participantId': 'p-bot',
        'timedOut': true,
      }),
      event('round:resumed', 7, {
        'roundNo': 1,
        'nextClueAt': '2026-11-12T10:00:15.000Z',
      }),
    ]);
    final resumed = afterWrong.currentRound! as RevealRound;
    expect(resumed.buzzHolderParticipantId, isNull);
    expect(resumed.lockedOutParticipantIds, {'p-bot'});
    expect(resumed.nextClueAt, DateTime.utc(2026, 11, 12, 10, 0, 15));

    final ended = applyBattleEvent(
      afterWrong,
      event('round:result', 8, {
        'roundNo': 1,
        'questionId': 'q-1',
        'winnerParticipantIds': ['p-human'],
        'reveal': <String, Object?>{},
        'points': [
          {'participantId': 'p-human', 'points': 10},
        ],
        'scores': [
          {'participantId': 'p-human', 'score': 10},
          {'participantId': 'p-bot', 'score': 0},
        ],
      }),
    );
    expect(ended.currentRound, isNull);
    expect(ended.scores, {'p-human': 10, 'p-bot': 0});
    expect(ended.finishedRounds.single.winnerParticipantIds, ['p-human']);
    expect(ended.finishedRounds.single.questionId, 'q-1');
    expect(ended.lastSeq, 8);
  });
}
