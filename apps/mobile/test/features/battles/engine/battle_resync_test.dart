import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/core/models/game_type.dart';

import '../../../helpers/fake_http_adapter.dart';
import '../lobby/lobby_fixtures.dart';
import '../support/battle_fixtures.dart';
import '../support/battle_session_harness.dart';
import '../support/battle_types.dart';

void main() {
  late BattleSessionHarness harness;

  setUp(() => harness = BattleSessionHarness());

  test('a seq gap sends battle:resync and applies the snapshot', () async {
    final container = await harness.createContainer();
    harness.socket.answerCommand = (event, payload) => event == 'battle:resync'
        ? const BattleCommandAccepted({
            'accepted': true,
            'snapshot': {
              'status': 'IN_PROGRESS',
              'gameType': 'BUZZER',
              'mode': 'MATCHMAKING',
              'players': [humanPlayerJson, botPlayerJson],
              'rounds': <Object>[],
              'scores': [
                {'participantId': 'p-human', 'score': 10},
              ],
              'seq': 7,
            },
          })
        : BattleCommandAccepted({...payload, 'accepted': true});
    await harness.receiveBattleFound(container);

    harness.socket.receive(
      'round:clue',
      battleEnvelope('round:clue', 5, {'roundNo': 1, 'index': 2, 'clue': 'x'}),
    );
    await pumpEventQueue();

    final (event, payload) = harness.socket.sentCommands.single;
    expect(event, 'battle:resync');
    expect(payload['lastSeq'], 1);
    final battle = container.read(battleSessionProvider).battle!;
    expect(battle.needsResync, isFalse);
    expect(battle.lastSeq, 7);
    expect(battle.scores['p-human'], 10);
  });

  test('a resync refused with NOT_PARTICIPANT ends the battle', () async {
    final container = await harness.createContainer();
    harness.socket.answerCommand = (event, payload) => event == 'battle:resync'
        ? const BattleCommandRejected('NOT_PARTICIPANT')
        : BattleCommandAccepted({...payload, 'accepted': true});
    await harness.receiveBattleFound(container);

    harness.socket.receive(
      'round:clue',
      battleEnvelope('round:clue', 5, {'roundNo': 1, 'index': 2, 'clue': 'x'}),
    );
    await pumpEventQueue();

    final battle = container.read(battleSessionProvider).battle!;
    expect(battle.phase, BattlePhase.endedWhileAway);
    expect(battle.isFinished, isTrue);
    expect(battle.needsResync, isFalse);
    expect(battle.currentRound, isNull);
  });

  test('a resync refused for another reason keeps the battle', () async {
    final container = await harness.createContainer();
    harness.socket.answerCommand = (event, payload) => event == 'battle:resync'
        ? const BattleCommandRejected(BattleCommandRejected.noAck)
        : BattleCommandAccepted({...payload, 'accepted': true});
    await harness.receiveBattleFound(container);

    await harness.controllerOf(container).resynchronizeBattle();

    expect(
      container.read(battleSessionProvider).battle?.phase,
      BattlePhase.waitingReady,
    );
  });

  test(
    'after a restart, a running battle is rebuilt from a snapshot, with the seat found',
    () async {
      harness.adapter = FakeHttpAdapter(
        (request) => request.path == '/v1/me/play-state'
            ? jsonResponse(
                playStateJson(
                  battle: {'battleId': battleId, 'status': 'IN_PROGRESS'},
                ),
              )
            : jsonResponse({...meJson, 'id': 'u-1'}),
      );
      harness.socket.answerCommand = (event, payload) =>
          const BattleCommandAccepted({
            'accepted': true,
            'snapshot': {
              'status': 'IN_PROGRESS',
              'gameType': 'BUZZER',
              'mode': 'MATCHMAKING',
              'players': [humanPlayerJson, botPlayerJson],
              'rounds': <Object>[],
              'scores': <Object>[],
              'seq': 12,
            },
          });
      final container = await harness.createContainer();

      await harness.controllerOf(container).resumePlayState();

      final (event, payload) = harness.socket.sentCommands.single;
      expect(event, 'battle:resync');
      expect(payload['battleId'], battleId);
      final battle = container.read(battleSessionProvider).battle!;
      expect(battle.youParticipantId, 'p-human');
      expect(battle.gameType, GameType.buzzer);
      expect(battle.lastSeq, 12);
      expect(battle.needsResync, isFalse);
    },
  );
}
