import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/battles/engine/domain/models/battle_command_result.dart';
import 'package:the_game/features/battles/engine/presentation/view_models/battle_session_view_model.dart';
import 'package:the_game/features/battles/games/vault/domain/models/vault_round.dart';
import 'package:the_game/features/battles/games/vault/presentation/actions/vault_actions.dart';

import '../../support/battle_fixtures.dart';
import '../../support/battle_session_harness.dart';

void main() {
  late BattleSessionHarness harness;

  setUp(() => harness = BattleSessionHarness());

  test(
    'a wrong vault try keeps your lockout and try count from the ack',
    () async {
      final container = await harness.createContainer();
      final controller = harness.controllerOf(container);

      await harness.receiveBattleFound(container);
      harness.socket.receive(
        'round:start',
        battleEnvelope('round:start', 2, {
          'roundNo': 1,
          'gameType': 'VAULT',
          'questions': ['q1', 'q2', 'q3', 'q4'],
          'slotCount': 4,
          'roundDeadlineAt': '2026-11-12T10:02:00.000Z',
          'firstLeakAt': '2026-11-12T10:00:45.000Z',
        }),
      );
      await pumpEventQueue();
      harness.socket.answerCommand = (_, payload) => BattleCommandAccepted({
        ...payload,
        'accepted': true,
        'data': {
          'opened': false,
          'lockedUntil': '2026-11-12T10:00:13.000Z',
          'tries': 1,
        },
      });
      await controller.vault.tryAnswers([11, 6, 23, 2]);

      final (event, payload) = harness.socket.sentCommands.last;
      expect(event, 'vault:try');
      expect(payload['answers'], [11, 6, 23, 2]);
      expect(payload['roundNo'], 1);
      final round =
          container.read(battleSessionProvider).battle!.currentRound!
              as VaultRound;
      expect(round.yourLockedUntil, DateTime.utc(2026, 11, 12, 10, 0, 13));
      expect(round.triesByParticipant, {'p-human': 1});
    },
  );
}
