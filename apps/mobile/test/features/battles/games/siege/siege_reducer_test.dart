import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/battles/games/siege/domain/models/siege_cell.dart';
import 'package:the_game/features/battles/games/siege/domain/models/siege_round.dart';

import '../../support/battle_state_helpers.dart';
import 'siege_fixtures.dart';

void main() {
  test('applies round:start, turn, moved, and missed in sequence', () {
    final afterStart = applyAll(foundBattle(), [
      event('round:start', 2, siegeRoundStartJson()),
      event('siege:turn', 3, siegeTurnJson()),
    ]);
    final r0 = afterStart.currentRound! as SiegeRound;
    expect(r0.phase, SiegePhase.playing);
    expect(r0.closedBy, everyElement(siegeCellOpen));
    expect(r0.positions['p-human'], const SiegeCoord(row: 2, col: 2));
    expect(r0.paths['p-human'], const [SiegeCoord(row: 2, col: 2)]);
    expect(r0.isReachable(const SiegeCoord(row: 1, col: 2)), isTrue);
    expect(r0.isReachable(const SiegeCoord(row: 0, col: 0)), isFalse);

    final afterMove = applyAll(afterStart, [
      event('siege:moved', 4, {
        'roundNo': 1,
        'turnNo': 1,
        'participantId': 'p-human',
        'from': {'row': 2, 'col': 2},
        'to': {'row': 1, 'col': 2},
        'answer': {'entityId': 'ent-cr7', 'name': 'Cristiano Ronaldo'},
      }),
      event(
        'siege:turn',
        5,
        siegeTurnJson(
          turnNo: 2,
          participantId: 'p-bot',
          reachable: const [
            {'row': 0, 'col': 1},
            {'row': 1, 'col': 0},
          ],
        ),
      ),
    ]);
    final r1 = afterMove.currentRound! as SiegeRound;
    expect(r1.closedBy[8], 'p-human');
    expect(r1.isOpenAt(const SiegeCoord(row: 2, col: 2)), isFalse);
    expect(r1.positions['p-human'], const SiegeCoord(row: 1, col: 2));
    expect(r1.paths['p-human'], const [
      SiegeCoord(row: 2, col: 2),
      SiegeCoord(row: 1, col: 2),
    ]);
    expect(r1.usedNames.map((ref) => ref.entityId), ['ent-cr7']);
    expect(r1.lastMove?.answer.name, 'Cristiano Ronaldo');
    expect(r1.turnParticipantId, 'p-bot');

    final afterMiss = applyAll(afterMove, [
      event('siege:missed', 6, {
        'roundNo': 1,
        'turnNo': 2,
        'participantId': 'p-bot',
        'cell': {'row': 0, 'col': 1},
        'reason': 'WRONG',
        'text': 'Unknown',
      }),
    ]);
    final r2 = afterMiss.currentRound! as SiegeRound;
    expect(r2.closedBy[1], isNull);
    expect(r2.positions['p-bot'], const SiegeCoord(row: 0, col: 0));
    expect(r2.lastMiss?.reason, SiegeMissReason.wrong);
    expect(r2.lastMiss?.text, 'Unknown');
  });
}
