import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/battles/battles_routes.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_command_result.dart';
import 'package:the_game/features/battles/games/lineup/presentation/views/lineup_screen.dart';

import '../../arena/arena_harness.dart';
import '../../support/battle_fixtures.dart';
import '../../support/battle_session_harness.dart';
import 'lineup_point_value_fixtures.dart';
import 'lineup_reveal_fixtures.dart';
import 'lineup_test_fixtures.dart';

void main() {
  Future<void> settleFrames(WidgetTester tester) async {
    await tester.pump();
    for (var frame = 0; frame < 10; frame++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  testWidgets(
    'submitting a name in LineupScreen sends lineup:answer through the session',
    (tester) async {
      final harness = BattleSessionHarness();
      await pumpArena(tester, harness, location: PlayPaths.searching);
      await tester.pump();

      harness.socket.receive(
        'battle:found',
        battleEnvelope('battle:found', 1, {
          'gameType': 'LINEUP',
          'mode': 'MATCHMAKING',
          'players': [humanPlayerJson, botPlayerJson],
          'youParticipantId': 'p-human',
          'config': {'roundCount': 3},
          'readyDeadlineAt': '2026-11-12T10:00:10.000Z',
        }),
      );
      await settleFrames(tester);

      harness.socket.receive(
        'battle:started',
        battleEnvelope('battle:started', 2, {
          'startedAt': serverTime,
          'players': [humanPlayerJson, botPlayerJson],
        }),
      );
      await settleFrames(tester);

      harness.socket.receive(
        'round:start',
        battleEnvelope('round:start', 3, {
          'roundNo': 1,
          'gameType': 'LINEUP',
          'title': lineupTitle(true),
          'slots': [
            for (final spec in lineupSpecs)
              {
                'slot': spec.slot,
                'line': spec.line,
                'role': spec.role,
                'captain': spec.isCaptain,
              },
          ],
          'shown': [
            {'entityId': 'p6', 'name': 'فابينيو'},
            {'entityId': 'fake', 'name': 'شاكيري'},
            {'entityId': 'p3', 'name': 'ماتيب'},
          ],
          'pointValues': lineupPointValuesJson,
          'roundDeadlineAt': '2026-11-12T10:01:00.000Z',
          'hintsAt': '2026-11-12T10:00:30.000Z',
        }),
      );
      await settleFrames(tester);

      expect(find.byType(LineupScreen), findsOneWidget);

      harness.socket.answerCommand = (_, payload) => BattleCommandAccepted({
        ...payload,
        'accepted': true,
        'data': {'result': 'PLACED', 'slot': 10, 'lockedUntil': null},
      });
      await tester.enterText(find.byType(TextField), 'صلاح');
      await tester.tap(find.text('ابعت'));
      await tester.pump();

      final (event, payload) = harness.socket.sentCommands.last;
      expect(event, 'lineup:answer');
      expect(payload['answer'], {'text': 'صلاح'});
      expect(payload['roundNo'], 1);
    },
  );

  testWidgets(
    'tapping Full lineup on LineupReveal opens LineupResult and reports question',
    (tester) async {
      final reported = <String>[];
      final harness = BattleSessionHarness();
      await pumpLineupScreen(
        tester,
        harness,
        buildLineupBattleState(
          isArabic: true,
          meScore: 7,
          rivalScore: 5,
          finishedRounds: [
            buildLineupRoundEnded(
              roundNo: 1,
              isArabic: true,
              mePoints: 7,
              rivalPoints: 5,
            ),
          ],
        ),
        onReportQuestion: reported.add,
      );
      expect(find.text('الجولة ليك'), findsOneWidget);

      await tester.tap(find.byKey(const Key('lineup-open-result')));
      await tester.pump();

      expect(find.text('كسبت الفقرة'), findsOneWidget);
      await tester.tap(find.byKey(const Key('lineup-report-question')));
      await tester.pump();
      expect(reported, ['q-1']);
      expect(find.text('وصلنا البلاغ، شكرًا'), findsOneWidget);
    },
  );
}
