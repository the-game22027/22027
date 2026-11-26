import 'package:flutter_test/flutter_test.dart';
import 'package:the_game/features/battles/games/thread/presentation/actions/thread_actions.dart';

import '../../support/battle_fixtures.dart';
import '../../support/battle_session_harness.dart';

void main() {
  late BattleSessionHarness harness;

  setUp(() => harness = BattleSessionHarness());

  test(
    'thread answers and jumps go out with the room and the round number',
    () async {
      final container = await harness.createContainer();
      final controller = harness.controllerOf(container);

      await harness.receiveBattleFound(container);
      harness.socket.receive(
        'round:start',
        battleEnvelope('round:start', 2, {
          'roundNo': 1,
          'gameType': 'THREAD',
          'roomCount': 5,
          'room': {'room': 0, 'question': 'Who won?', 'jumping': false},
          'roundDeadlineAt': '2026-11-12T10:02:30.000Z',
          'jumpsLeft': 1,
        }),
      );
      await pumpEventQueue();
      await controller.thread.jump(0);
      var (event, payload) = harness.socket.sentCommands.last;
      expect(event, 'thread:jump');
      expect(payload['room'], 0);
      expect(payload['roundNo'], 1);

      await controller.thread.answer(0, 'Real Madrid');
      (event, payload) = harness.socket.sentCommands.last;
      expect(event, 'thread:answer');
      expect(payload['answer'], {'text': 'Real Madrid'});
      expect(payload['room'], 0);
    },
  );
}
