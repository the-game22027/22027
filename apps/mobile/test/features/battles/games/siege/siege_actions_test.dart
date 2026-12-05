import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/battles/engine/domain/models/battle_command_result.dart';
import 'package:the_game/features/battles/games/siege/domain/models/siege_cell.dart';
import 'package:the_game/features/battles/games/siege/presentation/actions/siege_actions.dart';

import '../../support/battle_fixtures.dart';
import '../../support/battle_session_harness.dart';
import 'siege_fixtures.dart';

void main() {
  late BattleSessionHarness harness;

  setUp(() => harness = BattleSessionHarness());

  test('move emits siege:move with cell and answer and returns ack', () async {
    final container = await harness.createContainer();
    await harness.receiveBattleFound(container);
    harness.socket.receive(
      'round:start',
      battleEnvelope('round:start', 2, siegeRoundStartJson()),
    );
    await pumpEventQueue();

    final result = await harness
        .controllerOf(container)
        .siege
        .move(const SiegeCoord(row: 1, col: 2), 'Cristiano Ronaldo');

    expect(result, isA<BattleCommandAccepted>());
    expect(harness.socket.sentCommands.last.$1, 'siege:move');
    expect(harness.socket.sentCommands.last.$2['battleId'], battleId);
    expect(harness.socket.sentCommands.last.$2['roundNo'], 1);
    expect(harness.socket.sentCommands.last.$2['cell'], {'row': 1, 'col': 2});
    expect(harness.socket.sentCommands.last.$2['answer'], {
      'text': 'Cristiano Ronaldo',
    });
  });

  test(
    'move surfaces server refusal codes such as CELL_NOT_REACHABLE',
    () async {
      final container = await harness.createContainer();
      await harness.receiveBattleFound(container);
      harness.socket.receive(
        'round:start',
        battleEnvelope('round:start', 2, siegeRoundStartJson()),
      );
      await pumpEventQueue();
      harness.socket.answerCommand = (_, _) =>
          const BattleCommandRejected('CELL_NOT_REACHABLE');

      final result = await harness
          .controllerOf(container)
          .siege
          .move(const SiegeCoord(row: 0, col: 0), 'Messi');

      expect(result, isA<BattleCommandRejected>());
      expect((result as BattleCommandRejected).code, 'CELL_NOT_REACHABLE');
    },
  );
}
