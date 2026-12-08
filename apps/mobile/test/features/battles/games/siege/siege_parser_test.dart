import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/battles/engine/data/parsers/battle_snapshot_reader.dart';
import 'package:the_game/features/battles/engine/domain/events/battle_flow_events.dart';
import 'package:the_game/features/battles/games/siege/domain/events/siege_events.dart';
import 'package:the_game/features/battles/games/siege/domain/models/siege_cell.dart';
import 'package:the_game/features/battles/games/siege/domain/models/siege_reveal.dart';
import 'package:the_game/features/battles/games/siege/domain/models/siege_reveal_reader.dart';
import 'package:the_game/features/battles/games/siege/domain/models/siege_round.dart';

import '../../support/battle_fixtures.dart';
import '../../support/battle_state_helpers.dart';
import 'siege_fixtures.dart';

void main() {
  test('parses round:start, siege:turn, siege:moved, and siege:missed', () {
    final start =
        event('round:start', 2, siegeRoundStartJson()) as SiegeRoundStarted;
    expect(start.board.size, 3);
    expect(start.board.cells, hasLength(9));
    expect(start.board.cells.first.kind, SiegeCellKind.leagueGoals);
    expect(start.board.cells.first.threshold, 100);
    expect(start.board.cells[1].kind, SiegeCellKind.ballonDor);
    expect(start.board.cells[1].threshold, isNull);
    expect(start.firstMoverParticipantId, 'p-human');

    final turn = event('siege:turn', 3, siegeTurnJson()) as SiegeTurnStarted;
    expect(turn.turnNo, 1);
    expect(turn.reachable, const [
      SiegeCoord(row: 1, col: 2),
      SiegeCoord(row: 2, col: 1),
    ]);

    final moved =
        event('siege:moved', 4, {
              'roundNo': 1,
              'turnNo': 1,
              'participantId': 'p-human',
              'from': {'row': 2, 'col': 2},
              'to': {'row': 1, 'col': 2},
              'answer': {'entityId': 'ent-cr7', 'name': 'Cristiano Ronaldo'},
            })
            as SiegeMoved;
    expect(moved.answer.entityId, 'ent-cr7');
    expect(moved.answer.name, 'Cristiano Ronaldo');

    final missed =
        event('siege:missed', 5, {
              'roundNo': 1,
              'turnNo': 2,
              'participantId': 'p-bot',
              'cell': {'row': 0, 'col': 1},
              'reason': 'PLAYER_ALREADY_USED',
              'usedName': 'Cristiano Ronaldo',
            })
            as SiegeMissed;
    expect(missed.reason, SiegeMissReason.playerAlreadyUsed);
    expect(missed.usedName, 'Cristiano Ronaldo');
  });

  test('reads battle:snapshot currentRound for SIEGE', () {
    final restored = applyBattleSnapshot(foundBattle(), {
      'status': 'IN_PROGRESS',
      'gameType': 'SIEGE',
      'mode': 'MATCHMAKING',
      'players': [humanPlayerJson, botPlayerJson],
      'currentRound': {
        'roundNo': 1,
        'phase': 'PLAYING',
        'board': siegeBoardJson(),
        'closedBy': [
          'OPEN',
          null,
          'OPEN',
          'OPEN',
          'OPEN',
          'OPEN',
          'OPEN',
          'OPEN',
          'p-human',
        ],
        'positions': {
          'p-human': {'row': 1, 'col': 2},
          'p-bot': {'row': 0, 'col': 0},
        },
        'paths': {
          'p-human': [
            {'row': 2, 'col': 2},
            {'row': 1, 'col': 2},
          ],
          'p-bot': [
            {'row': 0, 'col': 0},
          ],
        },
        'usedNames': [
          {'entityId': 'ent-cr7', 'name': 'Cristiano Ronaldo'},
        ],
        'turnOf': 'p-bot',
        'turnNo': 2,
        'turnDeadlineAt': '2026-12-05T12:00:40.000Z',
        'reachable': [
          {'row': 1, 'col': 0},
        ],
      },
      'rounds': <Object>[],
      'scores': <Object>[],
      'seq': 10,
    });
    final round = restored.currentRound! as SiegeRound;
    expect(round.phase, SiegePhase.playing);
    expect(round.closedBy[1], isNull);
    expect(round.closedBy[8], 'p-human');
    expect(round.usedNames.single.entityId, 'ent-cr7');
    expect(round.turnParticipantId, 'p-bot');
    expect(round.reachable, const [SiegeCoord(row: 1, col: 0)]);
  });

  test('reads round:result reveal including burnt-cell answers', () {
    final ended =
        event('round:result', 9, {
              'roundNo': 1,
              'questionId': 'q-1',
              'winnerParticipantIds': ['p-human'],
              'reveal': {
                'outcome': 'TRAPPED',
                'trappedId': 'p-bot',
                'board': {
                  'closedBy': [
                    'OPEN',
                    null,
                    'OPEN',
                    null,
                    'OPEN',
                    'OPEN',
                    'OPEN',
                    'OPEN',
                    'p-human',
                  ],
                },
                'paths': {
                  'p-human': [
                    {'row': 2, 'col': 2},
                    {'row': 1, 'col': 2},
                  ],
                  'p-bot': [
                    {'row': 0, 'col': 0},
                  ],
                },
                'answers': {
                  '1': ['Cristiano Ronaldo', 'Bobby Charlton'],
                },
              },
              'points': [
                {'participantId': 'p-human', 'points': 10},
                {'participantId': 'p-bot', 'points': 0},
              ],
              'scores': [
                {'participantId': 'p-human', 'score': 10},
                {'participantId': 'p-bot', 'score': 0},
              ],
            })
            as RoundEnded;
    final reveal = tryReadSiegeReveal(ended)!;
    expect(reveal.outcome, SiegeOutcome.trapped);
    expect(reveal.trappedId, 'p-bot');
    expect(reveal.answers[1], ['Cristiano Ronaldo', 'Bobby Charlton']);
    expect(reveal.winnerIds, ['p-human']);
    expect(reveal.pointsByParticipant['p-human'], 10);
  });
}
