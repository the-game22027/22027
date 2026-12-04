import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/battles/engine/domain/models/battle_command_result.dart';
import 'package:the_game/features/battles/engine/presentation/view_models/battle_session_view_model.dart';
import 'package:the_game/features/battles/games/who_holds/domain/models/who_holds_models.dart';
import 'package:the_game/features/battles/games/who_holds/domain/models/who_holds_round.dart';
import 'package:the_game/features/battles/games/who_holds/presentation/actions/who_holds_actions.dart';

import '../../support/battle_fixtures.dart';
import '../../support/battle_session_harness.dart';
import 'who_holds_fixtures.dart';

void main() {
  late BattleSessionHarness harness;

  setUp(() => harness = BattleSessionHarness());

  Future<(WhoHoldsActions, WhoHoldsRound Function())> startPicking() async {
    final container = await harness.createContainer();
    await harness.receiveBattleFound(container);
    harness.socket.receive(
      'round:start',
      battleEnvelope('round:start', 2, whoHoldsRoundStart()),
    );
    harness.socket.receive(
      'whoHolds:conditions',
      battleEnvelope('whoHolds:conditions', 3, whoHoldsConditions()),
    );
    await pumpEventQueue();
    return (
      harness.controllerOf(container).whoHolds,
      () =>
          container.read(battleSessionProvider).battle!.currentRound!
              as WhoHoldsRound,
    );
  }

  test(
    'pickCard returns missing condition indices on PLAYER_MISSES_CONDITION',
    () async {
      final (actions, round) = await startPicking();
      harness.socket.answerCommand = (_, _) => const BattleCommandRejected(
        'PLAYER_MISSES_CONDITION',
        data: {
          'conditions': [1],
        },
      );

      final result = await actions.pickCard('بوفون');

      expect(result.accepted, isFalse);
      expect(result.refusalCode, 'PLAYER_MISSES_CONDITION');
      expect(result.missingConditions, [1]);
      expect(round().myCard, isNull);
    },
  );

  test('pickCard stores private card and chooseDeadlineAt on accept', () async {
    final (actions, round) = await startPicking();
    harness.socket.answerCommand = (_, _) => BattleCommandAccepted({
      'accepted': true,
      'data': {
        'card': {
          'cardNo': null,
          'entity': {'id': 'ent-zidane', 'name': 'زيدان'},
          'facts': [
            {
              'axis': 'NATION',
              'value': {'label': 'فرنسا'},
            },
            {
              'axis': 'BORN',
              'value': {'number': 1972},
            },
          ],
          'conditions': [
            whoHoldsCond('club:juventus', 'club', 'لعب في يوفنتوس'),
            whoHoldsCond('honour:ballon-dor', 'honour', 'كسب الكرة الذهبية'),
          ],
        },
        'chooseDeadlineAt': '2026-12-04T12:00:40.000Z',
      },
    });

    final result = await actions.pickCard('زيدان');

    expect(result.accepted, isTrue);
    expect(round().myCard?.entityName, 'زيدان');
    expect(round().chooseDeadlineAt, DateTime.utc(2026, 12, 4, 12, 0, 40));
    expect(round().seatOf('p-human').state, WhoHoldsSeatState.choosing);
  });

  test(
    'guessCard sends targetId and cardNo and stores lockedUntil on WRONG',
    () async {
      final (actions, round) = await startPicking();
      harness.socket.answerCommand = (_, _) => const BattleCommandAccepted({
        'accepted': true,
        'data': {'result': 'WRONG', 'lockedUntil': '2026-12-04T12:01:24.000Z'},
      });

      final result = await actions.guessCard(
        targetId: 'p-bot',
        cardNo: 2,
        text: 'أنيلكا',
      );

      expect(result.accepted, isTrue);
      expect(result.verdict, 'WRONG');
      expect(round().lockedUntil, DateTime.utc(2026, 12, 4, 12, 1, 24));
      expect(harness.socket.sentCommands.last.$1, 'whoHolds:guess');
      expect(harness.socket.sentCommands.last.$2['targetId'], 'p-bot');
      expect(harness.socket.sentCommands.last.$2['cardNo'], 2);
    },
  );

  test('showCondition and endMatch emit expected commands', () async {
    final (actions, _) = await startPicking();
    await actions.showCondition(1);
    await actions.endMatch();

    expect(harness.socket.sentCommands.map((cmd) => cmd.$1), [
      'whoHolds:show',
      'whoHolds:end',
    ]);
    expect(harness.socket.sentCommands.first.$2['condition'], 1);
  });
}
