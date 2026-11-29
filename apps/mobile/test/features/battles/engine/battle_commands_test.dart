import 'package:flutter_test/flutter_test.dart';

import '../support/battle_fixtures.dart';
import '../support/battle_session_harness.dart';
import '../support/battle_types.dart';

void main() {
  late BattleSessionHarness harness;

  setUp(() => harness = BattleSessionHarness());

  test('battle commands carry the battle id and the current round', () async {
    final container = await harness.createContainer();
    final controller = harness.controllerOf(container);

    expect(
      await controller.reveal.buzz(),
      isA<BattleCommandRejected>().having((r) => r.code, 'code', 'NO_ROUND'),
    );

    await harness.receiveBattleFound(container);
    await controller.markReady();
    harness.socket.receive(
      'round:start',
      battleEnvelope('round:start', 2, {
        'roundNo': 3,
        'gameType': 'BUZZER',
        'answerKind': 'PLAYER',
        'stepCount': 4,
      }),
    );
    await pumpEventQueue();
    await controller.reveal.buzz();
    await controller.reveal.answerWithText('رونالدوو');

    expect(harness.socket.sentEventNames, [
      'battle:ready',
      'round:buzz',
      'round:answer',
    ]);
    final (_, answer) = harness.socket.sentCommands.last;
    expect(answer['battleId'], battleId);
    expect(answer['roundNo'], 3);
    expect(answer['answer'], {'text': 'رونالدوو'});
  });

  test(
    'a rock-paper-scissors pick names the current attempt and is remembered',
    () async {
      final container = await harness.createContainer();
      final controller = harness.controllerOf(container);

      expect(
        await controller.pickRockPaperScissors(RockPaperScissorsChoice.rock),
        isA<BattleCommandRejected>(),
      );
      await harness.receiveBattleFound(container);
      harness.socket.receive(
        'battle:rps-start',
        battleEnvelope('battle:rps-start', 2, {
          'attempt': 1,
          'pickDeadlineAt': '2026-11-12T10:00:08.000Z',
        }),
      );
      await pumpEventQueue();
      await controller.pickRockPaperScissors(RockPaperScissorsChoice.paper);

      final (event, payload) = harness.socket.sentCommands.last;
      expect(event, 'battle:rps-pick');
      expect(payload['battleId'], battleId);
      expect(payload['attempt'], 1);
      expect(payload['choice'], 'PAPER');
      expect(
        container.read(battleSessionProvider).battle!.firstMoverDuel!.hasPicked,
        isTrue,
      );
    },
  );

  test('a finished battle is dismissed only once it is finished', () async {
    final container = await harness.createContainer();
    await harness.receiveBattleFound(container);
    final controller = harness.controllerOf(container)..dismissFinishedBattle();
    expect(container.read(battleSessionProvider).battle, isNotNull);

    harness.socket.receive(
      'battle:cancelled',
      battleEnvelope('battle:cancelled', 2, {'reason': 'READY_TIMEOUT'}),
    );
    await pumpEventQueue();
    controller.dismissFinishedBattle();

    expect(container.read(battleSessionProvider).battle, isNull);
  });
}
