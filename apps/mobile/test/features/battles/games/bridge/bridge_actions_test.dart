import 'package:flutter_test/flutter_test.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_command_result.dart';
import 'package:the_game/features/battles/games/bridge/presentation/actions/bridge_actions.dart';

import '../../support/battle_fixtures.dart';
import '../../support/battle_session_harness.dart';

void main() {
  late BattleSessionHarness harness;

  setUp(() => harness = BattleSessionHarness());

  test('bridge picks and answers go out with the round number', () async {
    final container = await harness.createContainer();
    final controller = harness.controllerOf(container);

    await harness.receiveBattleFound(container);
    harness.socket.receive(
      'round:start',
      battleEnvelope('round:start', 2, {
        'roundNo': 1,
        'gameType': 'BRIDGE',
        'size': 3,
        'clubs': [
          for (var index = 0; index < 9; index++)
            {'entityId': 'club$index', 'name': 'Club $index'},
        ],
        'lines': [
          {'line': 0, 'from': 0, 'to': 1},
        ],
        'firstPickerId': 'p-human',
        'goalsSince': '2012-13',
      }),
    );
    await pumpEventQueue();
    await controller.bridge.pickLine(0);
    var (event, payload) = harness.socket.sentCommands.last;
    expect(event, 'bridge:pick');
    expect(payload['line'], 0);
    expect(payload['roundNo'], 1);

    harness.socket.answerCommand = (_, payload) => BattleCommandAccepted({
      ...payload,
      'accepted': true,
      'data': {'result': 'RIGHT'},
    });
    final result = await controller.bridge.answer('Kane');
    (event, payload) = harness.socket.sentCommands.last;
    expect(event, 'bridge:answer');
    expect(payload['answer'], {'text': 'Kane'});
    expect(result, isA<BattleCommandAccepted>());
  });
}
