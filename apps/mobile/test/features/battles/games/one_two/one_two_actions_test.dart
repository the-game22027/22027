import 'package:flutter_test/flutter_test.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_command_result.dart';
import 'package:the_game/features/battles/games/one_two/presentation/actions/one_two_actions.dart';

import '../../support/battle_fixtures.dart';
import '../../support/battle_session_harness.dart';

void main() {
  late BattleSessionHarness harness;

  setUp(() => harness = BattleSessionHarness());

  test('one-two passes and answers go out with the round number', () async {
    final container = await harness.createContainer();
    final controller = harness.controllerOf(container);

    await harness.receiveBattleFound(container);
    harness.socket.receive(
      'round:start',
      battleEnvelope('round:start', 2, {
        'roundNo': 1,
        'gameType': 'ONE_TWO',
        'seed': {'entityId': 'ramos', 'name': 'Ramos'},
        'passerId': 'p-human',
      }),
    );
    await pumpEventQueue();
    await controller.oneTwo.pass('FACED_IN_FINAL');
    var (event, payload) = harness.socket.sentCommands.last;
    expect(event, 'oneTwo:pass');
    expect(payload['passType'], 'FACED_IN_FINAL');
    expect(payload['roundNo'], 1);

    harness.socket.answerCommand = (_, payload) => BattleCommandAccepted({
      ...payload,
      'accepted': true,
      'data': {'result': 'RETURNED'},
    });
    final result = await controller.oneTwo.answer('Godin');
    (event, payload) = harness.socket.sentCommands.last;
    expect(event, 'oneTwo:answer');
    expect(payload['answer'], {'text': 'Godin'});
    expect(result, isA<BattleCommandAccepted>());
  });
}
