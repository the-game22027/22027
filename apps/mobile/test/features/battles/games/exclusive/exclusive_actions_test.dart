import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/battles/engine/domain/models/battle_command_result.dart';
import 'package:the_game/features/battles/engine/presentation/view_models/battle_session_view_model.dart';
import 'package:the_game/features/battles/games/exclusive/domain/models/exclusive_parts.dart';
import 'package:the_game/features/battles/games/exclusive/domain/models/exclusive_round.dart';
import 'package:the_game/features/battles/games/exclusive/presentation/actions/exclusive_actions.dart';

import '../../support/battle_fixtures.dart';
import '../../support/battle_session_harness.dart';
import 'exclusive_fixtures.dart';

void main() {
  late BattleSessionHarness harness;

  setUp(() => harness = BattleSessionHarness());

  /// A battle in the writing phase of round 2, and a way to read its round.
  Future<(ExclusiveActions, ExclusiveRound Function())> startWriting() async {
    final container = await harness.createContainer();
    await harness.receiveBattleFound(container);
    harness.socket.receive(
      'round:start',
      battleEnvelope('round:start', 2, exclusiveRoundStart()),
    );
    harness.socket.receive(
      'exclusive:picked',
      battleEnvelope('exclusive:picked', 3, exclusivePicked()),
    );
    await pumpEventQueue();
    return (
      harness.controllerOf(container).exclusive,
      () =>
          container.read(battleSessionProvider).battle!.currentRound!
              as ExclusiveRound,
    );
  }

  Map<String, Object?> entriesAck(List<Map<String, Object?>> entries) => {
    'accepted': true,
    'data': {'entries': entries},
  };

  test('each command goes out with its round number and fields', () async {
    final (actions, _) = await startWriting();

    await actions.pickList(1);
    await actions.writeName(0, 'ميسي');
    await actions.clearSlot(0);
    await actions.readFriend('p-bot', 'كاكا');
    await actions.lockEntries();

    final sent = harness.socket.sentCommands;
    expect(sent.map((command) => command.$1), [
      'exclusive:pick',
      'exclusive:write',
      'exclusive:clear',
      'exclusive:read',
      'exclusive:lock',
    ]);
    expect(sent[0].$2['roundNo'], 2);
    expect(sent[0].$2['list'], 1);
    expect(sent[1].$2['answer'], {'text': 'ميسي'});
    expect(sent[1].$2['slot'], 0);
    expect(sent[3].$2['targetId'], 'p-bot');
    expect(sent[4].$2['roundNo'], 2);
  });

  test(
    'an accepted write shows your own slots as the server echoes them',
    () async {
      final (actions, round) = await startWriting();
      harness.socket.answerCommand = (_, _) => BattleCommandAccepted(
        entriesAck([
          {'slot': 0, 'kind': 'NAME', 'text': 'ميسي'},
        ]),
      );

      await actions.writeName(0, 'ميسي');

      expect(round().entryInSlot(0)?.text, 'ميسي');
      expect(round().entryInSlot(1), isNull);
    },
  );

  test(
    'clearing a slot frees it, clearing a read gives the read back',
    () async {
      final (actions, round) = await startWriting();
      harness.socket.answerCommand = (_, _) => BattleCommandAccepted(
        entriesAck([
          {'slot': 0, 'kind': 'NAME', 'text': 'ميسي'},
          {'slot': 2, 'kind': 'READ', 'text': 'كاكا', 'targetId': 'p-bot'},
        ]),
      );
      await actions.readFriend('p-bot', 'كاكا');
      expect(round().readsUsed, 1);

      harness.socket.answerCommand = (_, _) => BattleCommandAccepted(
        entriesAck([
          {'slot': 0, 'kind': 'NAME', 'text': 'ميسي'},
        ]),
      );
      await actions.clearSlot(2);

      expect(round().readsUsed, 0);
      expect(round().entryInSlot(2), isNull);
      expect(round().entryInSlot(0)?.text, 'ميسي');
    },
  );

  test('a refused command changes nothing', () async {
    final (actions, round) = await startWriting();
    harness.socket.answerCommand = (_, _) => BattleCommandAccepted(
      entriesAck([
        {'slot': 0, 'kind': 'NAME', 'text': 'ميسي'},
      ]),
    );
    await actions.writeName(0, 'ميسي');

    harness.socket.answerCommand = (_, _) =>
        const BattleCommandRejected('LOCKED');
    final result = await actions.writeName(1, 'نيدفيد');

    expect(result, isA<BattleCommandRejected>());
    expect(round().entries, hasLength(1));
  });

  test('an accepted lock marks you locked before the progress event', () async {
    final (actions, round) = await startWriting();

    await actions.lockEntries();

    expect(round().progressOf('p-human').isLocked, isTrue);
    expect(round().progressOf('p-bot').isLocked, isFalse);
  });

  test('a refused lock leaves you unlocked', () async {
    final (actions, round) = await startWriting();
    harness.socket.answerCommand = (_, _) =>
        const BattleCommandRejected('NOT_WRITING');

    await actions.lockEntries();

    expect(round().progressOf('p-human').isLocked, isFalse);
  });

  test(
    'your entries stay yours: other players\' progress never has text',
    () async {
      final (_, round) = await startWriting();
      harness.socket.receive(
        'exclusive:progress',
        battleEnvelope('exclusive:progress', 4, {
          'roundNo': 2,
          'participantId': 'p-bot',
          'filled': 3,
          'locked': true,
        }),
      );
      await pumpEventQueue();

      expect(round().progressOf('p-bot').filled, 3);
      expect(round().entries, isEmpty);
      expect(const ExclusiveProgress(filled: 1, isLocked: false).filled, 1);
    },
  );
}
