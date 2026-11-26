import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/battles/engine/domain/models/battle_command_result.dart';
import 'package:the_game/features/battles/engine/presentation/view_models/battle_session_view_model.dart';
import 'package:the_game/features/battles/games/mines/domain/models/mines_round.dart';
import 'package:the_game/features/battles/games/mines/presentation/actions/mines_actions.dart';

import '../../support/battle_fixtures.dart';
import '../../support/battle_session_harness.dart';

void main() {
  late BattleSessionHarness harness;

  setUp(() => harness = BattleSessionHarness());

  test(
    'a mine bury keeps the mines from the ack and counts wrong tries',
    () async {
      final container = await harness.createContainer();
      final controller = harness.controllerOf(container);

      await harness.receiveBattleFound(container);
      harness.socket.receive(
        'round:start',
        battleEnvelope('round:start', 2, {
          'roundNo': 1,
          'gameType': 'MINES',
          'criteria': [
            {
              'kind': 'CLUB',
              'entity': {'entityId': 'arsenal', 'name': 'Arsenal'},
            },
            {
              'kind': 'NATIONALITY',
              'entity': {'entityId': 'france', 'name': 'France'},
            },
          ],
          'answerCount': 25,
          'minesPerPlayer': 3,
          'hearts': 3,
          'buryDeadlineAt': '2026-11-12T10:00:30.000Z',
          'firstTurnParticipantId': 'p-human',
        }),
      );
      await pumpEventQueue();
      harness.socket.answerCommand = (_, payload) => BattleCommandAccepted({
        ...payload,
        'accepted': true,
        'data': {
          'mines': [
            {
              'player': {'entityId': 'henry', 'name': 'Thierry Henry'},
              'auto': false,
            },
          ],
          'wrongTriesLeft': 3,
        },
      });
      await controller.mines.bury('هنري');

      final (event, payload) = harness.socket.sentCommands.last;
      expect(event, 'mines:bury');
      expect(payload['roundNo'], 1);
      expect(payload['answer'], {'text': 'هنري'});
      MinesRound round() =>
          container.read(battleSessionProvider).battle!.currentRound!
              as MinesRound;
      expect(round().yourMines.single.player.name, 'Thierry Henry');
      expect(round().wrongTriesLeft, 3);

      harness.socket.answerCommand = (_, _) =>
          const BattleCommandRejected('NOT_IN_CATEGORY');
      await controller.mines.bury('دروجبا');
      expect(round().wrongTriesLeft, 2);

      await controller.mines.scan('بيريس');
      await controller.mines.answer('بيريس');
      expect(harness.socket.sentEventNames.reversed.take(2), [
        'mines:answer',
        'mines:scan',
      ]);
    },
  );
}
