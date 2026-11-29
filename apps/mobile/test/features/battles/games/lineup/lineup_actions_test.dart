import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/battles/engine/domain/models/battle_command_result.dart';
import 'package:the_game/features/battles/engine/presentation/view_models/battle_session_view_model.dart';
import 'package:the_game/features/battles/games/lineup/domain/models/lineup_round.dart';
import 'package:the_game/features/battles/games/lineup/presentation/actions/lineup_actions.dart';

import '../../support/battle_fixtures.dart';
import '../../support/battle_session_harness.dart';

void main() {
  late BattleSessionHarness harness;

  setUp(() => harness = BattleSessionHarness());

  test(
    'a lineup answer keeps your lockout and your spent accusation from the ack',
    () async {
      final container = await harness.createContainer();
      final controller = harness.controllerOf(container);

      await harness.receiveBattleFound(container);
      harness.socket.receive(
        'round:start',
        battleEnvelope('round:start', 2, {
          'roundNo': 1,
          'gameType': 'LINEUP',
          'title': 'final',
          'slots': [
            for (var index = 0; index < 11; index++)
              {'slot': index, 'line': 'DEF', 'role': null, 'captain': false},
          ],
          'shown': [
            {'entityId': 'p1', 'name': 'One'},
            {'entityId': 'fake', 'name': 'Bench'},
            {'entityId': 'p2', 'name': 'Two'},
          ],
          'pointValues': {
            'correct': 1,
            'captain': 2,
            'accuseRight': 3,
            'accuseWrong': -2,
          },
          'roundDeadlineAt': '2026-11-12T10:01:00.000Z',
          'hintsAt': null,
        }),
      );
      await pumpEventQueue();
      harness.socket.answerCommand = (_, payload) => BattleCommandAccepted({
        ...payload,
        'accepted': true,
        'data': {'result': 'ACCUSED_WRONG', 'lockedUntil': null},
      });
      await controller.lineup.answer('One');

      final (event, payload) = harness.socket.sentCommands.last;
      expect(event, 'lineup:answer');
      expect(payload['answer'], {'text': 'One'});
      expect(payload['roundNo'], 1);
      var round =
          container.read(battleSessionProvider).battle!.currentRound!
              as LineupRound;
      expect(round.hasUsedYourAccusation, isTrue);
      expect(round.yourLockedUntil, isNull);

      harness.socket.answerCommand = (_, payload) => BattleCommandAccepted({
        ...payload,
        'accepted': true,
        'data': {'result': 'WRONG', 'lockedUntil': '2026-11-12T10:00:12.000Z'},
      });
      await controller.lineup.answer('Nobody');
      round =
          container.read(battleSessionProvider).battle!.currentRound!
              as LineupRound;
      expect(round.yourLockedUntil, DateTime.utc(2026, 11, 12, 10, 0, 12));
    },
  );
}
