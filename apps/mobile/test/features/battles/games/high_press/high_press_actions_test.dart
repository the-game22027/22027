import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/battles/games/high_press/presentation/actions/high_press_actions.dart';

import '../../support/battle_fixtures.dart';
import '../../support/battle_session_harness.dart';
import 'high_press_payloads.dart';

void main() {
  late BattleSessionHarness harness;

  setUp(() => harness = BattleSessionHarness());

  test(
    'high press stack, challenge, claim and proof go out with the round number',
    () async {
      final container = await harness.createContainer();
      final controller = harness.controllerOf(container);

      await harness.receiveBattleFound(container);
      harness.socket.receive(
        'round:start',
        battleEnvelope('round:start', 2, highPressRoundStart()),
      );
      await pumpEventQueue();

      await controller.highPress.stack('pos:GK');
      var (event, payload) = harness.socket.sentCommands.last;
      expect(event, 'press:stack');
      expect(payload['cardId'], 'pos:GK');
      expect(payload['roundNo'], 1);

      await controller.highPress.challenge();
      (event, payload) = harness.socket.sentCommands.last;
      expect(event, 'press:challenge');
      expect(payload['roundNo'], 1);

      await controller.highPress.claim();
      (event, payload) = harness.socket.sentCommands.last;
      expect(event, 'press:claim');

      await controller.highPress.prove('Courtois');
      (event, payload) = harness.socket.sentCommands.last;
      expect(event, 'press:prove');
      expect(payload['answer'], {'text': 'Courtois'});
    },
  );
}
