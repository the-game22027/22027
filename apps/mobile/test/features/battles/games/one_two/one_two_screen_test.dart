import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/battles/battles_routes.dart';

import '../../arena/arena_harness.dart';
import '../../support/battle_fixtures.dart';
import '../../support/battle_session_harness.dart';

void main() {
  Future<void> settleFrames(WidgetTester tester) async {
    await tester.pump();
    for (var frame = 0; frame < 10; frame++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  const ramos = {'entityId': 'ramos', 'name': 'سيرجيو راموس'};
  const messi = {'entityId': 'messi', 'name': 'ليونيل ميسي'};

  testWidgets(
    'the result names what the rival typed, even when round:result comes in the same frame',
    (tester) async {
      final harness = BattleSessionHarness();
      await pumpArena(tester, harness, location: PlayPaths.searching);
      await tester.pump();
      void receive(String type, int seq, Map<String, Object?> data) =>
          harness.socket.receive(type, battleEnvelope(type, seq, data));

      receive('battle:found', 1, {
        'gameType': 'ONE_TWO',
        'mode': 'MATCHMAKING',
        'players': [humanPlayerJson, botPlayerJson],
        'youParticipantId': 'p-human',
        'config': {'targetScore': 3},
        'readyDeadlineAt': '2026-11-12T10:00:10.000Z',
      });
      await settleFrames(tester);
      receive('battle:started', 2, {
        'startedAt': serverTime,
        'players': [humanPlayerJson, botPlayerJson],
      });
      await settleFrames(tester);
      receive('round:start', 3, {
        'roundNo': 1,
        'gameType': 'ONE_TWO',
        'seed': ramos,
        'passerId': 'p-human',
      });
      receive('oneTwo:passed', 4, {
        'roundNo': 1,
        'passType': 'SCORED_IN_SAME_MATCH',
        'receiverId': 'p-bot',
        'answerDeadlineAt': '2026-11-12T10:00:15.000Z',
        'random': false,
      });
      await settleFrames(tester);

      // No frame between the two: the round is already gone when the screen rebuilds.
      receive('oneTwo:missed', 5, {
        'roundNo': 1,
        'participantId': 'p-bot',
        'reason': 'WRONG',
        'entity': messi,
      });
      receive('round:result', 6, {
        'roundNo': 1,
        'questionId': 'q-seed',
        'winnerParticipantIds': ['p-human'],
        'reveal': {
          'seed': ramos,
          'chain': <Object>[],
          'endReason': 'MISSED',
          'missed': {
            'participantId': 'p-bot',
            'reason': 'WRONG',
            'passType': 'SCORED_IN_SAME_MATCH',
          },
          'examples': <Object>[],
        },
        'points': <Object>[],
        'scores': <Object>[],
      });
      await settleFrames(tester);

      expect(find.text('ليونيل ميسي'), findsOneWidget);
    },
  );
}
