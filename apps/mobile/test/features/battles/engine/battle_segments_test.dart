import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/core/models/game_type.dart';

import '../support/battle_fixtures.dart';
import '../support/battle_state_helpers.dart';
import '../support/battle_types.dart';

void main() {
  group('a battle of several games (08 §19)', () {
    BattleState segmentedBattle() => createBattleStateFromFound(
      event('battle:found', 1, {
            'gameType': 'BUZZER',
            'segments': [
              {'segmentNo': 1, 'gameType': 'BUZZER', 'roundCount': 1},
              {'segmentNo': 2, 'gameType': 'GRID', 'roundCount': 1},
            ],
            'mode': 'MATCHMAKING',
            'players': [humanPlayerJson, botPlayerJson],
            'youParticipantId': 'p-human',
            'config': {'roundCount': 1},
            'readyDeadlineAt': '2026-11-12T10:00:10.000Z',
          })
          as BattleFound,
    );
    Map<String, Object?> line(String id, int points, int place, int pp) => {
      'participantId': id,
      'points': points,
      'place': place,
      'placePoints': pp,
    };

    test(
      'switches game and rules at segment:start and keeps each segment\'s places',
      () {
        final state = applyAll(segmentedBattle(), [
          event('battle:started', 2, {
            'startedAt': '2026-11-12T10:00:03.000Z',
            'players': [humanPlayerJson, botPlayerJson],
          }),
          event('segment:start', 3, {
            'segmentNo': 1,
            'gameType': 'BUZZER',
            'roundCount': 1,
            'firstRoundNo': 1,
            'config': {'roundCount': 1},
          }),
          event('round:start', 4, {
            'roundNo': 1,
            'gameType': 'BUZZER',
            'answerKind': 'PLAYER',
            'stepCount': 3,
            'segmentNo': 1,
          }),
          event('segment:end', 5, {
            'segmentNo': 1,
            'results': [line('p-human', 3, 1, 1), line('p-bot', 0, 2, 0)],
          }),
          event('segment:start', 6, {
            'segmentNo': 2,
            'gameType': 'GRID',
            'roundCount': 1,
            'firstRoundNo': 2,
            'config': {'roundCount': 1, 'turnMs': 1000},
          }),
        ]);

        expect(state.segments.map((segment) => segment.gameType), [
          GameType.buzzer,
          GameType.grid,
        ]);
        expect(state.gameType, GameType.grid);
        expect(state.currentSegmentNo, 2);
        expect(
          state.currentRound,
          isNull,
          reason: 'the last Buzzer round is not shown as the Grid game starts',
        );
        expect(state.publicConfig['turnMs'], 1000);
        expect(state.segments.first.results?.first.placePoints, 1);
        expect(state.segments.last.results, isNull);
        expect(state.placePointsOf('p-human'), 1);
        expect(state.placePointsOf('p-bot'), 0);
      },
    );

    test(
      'a snapshot brings back the segments, their results and the current one',
      () {
        final state = applyBattleSnapshot(segmentedBattle(), {
          'status': 'IN_PROGRESS',
          'gameType': 'GRID',
          'segmentNo': 2,
          'segments': [
            {
              'segmentNo': 1,
              'gameType': 'BUZZER',
              'roundCount': 1,
              'results': [line('p-human', 0, 2, 0), line('p-bot', 2, 1, 1)],
            },
            {'segmentNo': 2, 'gameType': 'GRID', 'roundCount': 1},
          ],
          'config': {'roundCount': 1, 'turnMs': 1000},
          'mode': 'MATCHMAKING',
          'players': [humanPlayerJson, botPlayerJson],
          'rounds': <Object>[],
          'scores': [
            {'participantId': 'p-human', 'score': 0},
            {'participantId': 'p-bot', 'score': 2},
          ],
          'seq': 9,
        });

        expect(state.gameType, GameType.grid);
        expect(state.currentSegmentNo, 2);
        expect(state.publicConfig['turnMs'], 1000);
        expect(state.placePointsOf('p-bot'), 1);
      },
    );
  });
}
