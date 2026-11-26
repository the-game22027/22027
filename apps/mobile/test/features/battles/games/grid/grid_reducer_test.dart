import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/battles/engine/data/parsers/battle_snapshot_reader.dart';
import 'package:the_game/features/battles/games/grid/domain/models/grid_round.dart';

import '../../support/battle_fixtures.dart';
import '../../support/battle_state_helpers.dart';

void main() {
  test('a grid round: turns, claims and a board from a snapshot', () {
    Map<String, Object?> criterion(String kind, String id) => {
      'kind': kind,
      'entity': {'entityId': id, 'name': id},
    };
    final rows = [
      for (final id in ['a', 'b', 'c']) criterion('CLUB', id),
    ];
    final cols = [
      for (final id in ['x', 'y', 'z']) criterion('NATIONALITY', id),
    ];

    final state = applyAll(foundBattle(), [
      event('round:start', 2, {
        'roundNo': 1,
        'gameType': 'GRID',
        'rows': rows,
        'cols': cols,
        'firstTurnParticipantId': 'p-human',
      }),
      event('grid:turn', 3, {
        'roundNo': 1,
        'participantId': 'p-human',
        'turnDeadlineAt': '2026-11-12T10:00:30.000Z',
        'attemptsLeft': 1,
      }),
      event('grid:claimed', 4, {
        'roundNo': 1,
        'cell': {'row': 0, 'col': 2},
        'participantId': 'p-human',
        'player': {'entityId': 'e-1', 'name': 'Salah'},
      }),
    ]);
    final grid = state.currentRound! as GridRound;
    expect(grid.cellOwners, {const GridCell(row: 0, col: 2): 'p-human'});
    expect(grid.attemptsLeft, 1);

    final restored = applyBattleSnapshot(state, {
      'status': 'IN_PROGRESS',
      'gameType': 'GRID',
      'mode': 'MATCHMAKING',
      'players': [humanPlayerJson, botPlayerJson],
      'currentRound': {
        'roundNo': 1,
        'rows': rows,
        'cols': cols,
        'phase': 'TURN',
        'board': [
          {
            'cell': {'row': 0, 'col': 2},
            'owner': 'p-human',
          },
          {
            'cell': {'row': 1, 'col': 1},
            'owner': null,
          },
        ],
        'turnOf': 'p-bot',
        'attemptsLeft': 1,
        'deadlines': {'turnDeadlineAt': '2026-11-12T10:00:45.000Z'},
      },
      'rounds': <Object>[],
      'scores': <Object>[],
      'seq': 6,
    });
    final restoredGrid = restored.currentRound! as GridRound;
    expect(restoredGrid.cellOwners, hasLength(1));
    expect(restoredGrid.turnParticipantId, 'p-bot');
  });
}
