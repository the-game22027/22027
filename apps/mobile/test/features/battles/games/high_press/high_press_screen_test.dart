import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/battles/battles_routes.dart';
import 'package:the_game/features/battles/games/high_press/presentation/views/high_press_screen.dart';

import '../../arena/arena_harness.dart';
import '../../support/battle_fixtures.dart';
import '../../support/battle_session_harness.dart';
import 'high_press_payloads.dart';

void main() {
  Future<void> settleFrames(WidgetTester tester) async {
    await tester.pump();
    for (var frame = 0; frame < 10; frame++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  testWidgets(
    'HighPressScreen sends press:stack, press:challenge, press:claim and press:prove',
    (tester) async {
      final harness = BattleSessionHarness();
      await pumpArena(tester, harness, location: PlayPaths.searching);
      await tester.pump();

      harness.socket.receive(
        'battle:found',
        battleEnvelope('battle:found', 1, {
          'gameType': 'HIGH_PRESS',
          'mode': 'MATCHMAKING',
          'players': [humanPlayerJson, botPlayerJson],
          'youParticipantId': 'p-human',
          'config': {'roundCount': 3, 'turnMs': 12000, 'proveMs': 15000},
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
      harness.socket.receive(
        'round:start',
        battleEnvelope('round:start', 3, highPressRoundStart()),
      );
      harness.socket.receive(
        'press:turn',
        battleEnvelope('press:turn', 4, {
          'roundNo': 1,
          'participantId': 'p-human',
          'depth': 1,
          'pot': 6,
          'canStack': true,
          'canChallenge': true,
          'canClaim': true,
          'turnDeadlineAt': '2026-11-12T10:00:12.000Z',
          'cards': [goalkeeperCard],
        }),
      );
      await settleFrames(tester);

      expect(find.byType(HighPressScreen), findsOneWidget);

      await tester.tap(find.byKey(const Key('press-card-pos:GK')));
      await tester.pump();
      expect(harness.socket.sentCommands.last.$1, 'press:stack');
      expect(harness.socket.sentCommands.last.$2['cardId'], 'pos:GK');

      await tester.tap(find.byKey(const Key('press-challenge')));
      await tester.pump();
      expect(harness.socket.sentCommands.last.$1, 'press:challenge');

      await tester.tap(find.byKey(const Key('press-claim')));
      await tester.pump();
      expect(harness.socket.sentCommands.last.$1, 'press:claim');

      harness.socket.receive(
        'press:prove-started',
        battleEnvelope('press:prove-started', 5, {
          'roundNo': 1,
          'kind': 'CLAIM',
          'callerId': 'p-human',
          'proverId': 'p-human',
          'pot': 16,
          'proveDeadlineAt': '2026-11-12T10:00:15.000Z',
        }),
      );
      await settleFrames(tester);

      await tester.enterText(find.byType(TextField), 'كورتوا');
      await tester.tap(find.text('أثبت'));
      await tester.pump();
      expect(harness.socket.sentCommands.last.$1, 'press:prove');
      expect(harness.socket.sentCommands.last.$2['answer'], {'text': 'كورتوا'});
    },
  );
}
