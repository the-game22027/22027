import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/battles/games/grid/domain/models/grid_round.dart';
import 'package:the_game/features/battles/games/grid/presentation/actions/grid_actions.dart';

import '../../support/battle_fixtures.dart';
import '../../support/battle_session_harness.dart';

void main() {
  late BattleSessionHarness harness;

  setUp(() => harness = BattleSessionHarness());

  test('a grid claim sends the cell and the typed text', () async {
    final container = await harness.createContainer();
    final controller = harness.controllerOf(container);
    Map<String, Object?> criterion(String kind) => {
      'kind': kind,
      'entity': {'entityId': kind, 'name': kind},
    };

    await harness.receiveBattleFound(container);
    harness.socket.receive(
      'round:start',
      battleEnvelope('round:start', 2, {
        'roundNo': 1,
        'gameType': 'GRID',
        'rows': [for (var i = 0; i < 3; i++) criterion('CLUB')],
        'cols': [for (var i = 0; i < 3; i++) criterion('NATIONALITY')],
        'firstTurnParticipantId': 'p-human',
      }),
    );
    await pumpEventQueue();
    await controller.grid.claimCell(const GridCell(row: 0, col: 1), 'زيدان');

    final (event, claim) = harness.socket.sentCommands.last;
    expect(event, 'grid:claim');
    expect(claim['roundNo'], 1);
    expect(claim['cell'], {'row': 0, 'col': 1});
    expect(claim['answer'], {'text': 'زيدان'});
  });
}
