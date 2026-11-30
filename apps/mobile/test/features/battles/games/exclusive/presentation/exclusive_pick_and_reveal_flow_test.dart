import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:the_game/features/battles/engine/data/parsers/battle_snapshot_reader.dart';
import 'package:the_game/features/battles/games/exclusive/presentation/views/exclusive_screen.dart';

import '../../../support/battle_fixtures.dart';
import '../../../support/battle_session_harness.dart';
import '../../../support/battle_state_helpers.dart';
import '../exclusive_fixtures.dart';
import 'exclusive_screen_fixtures.dart';

void main() {
  late BattleSessionHarness harness;

  setUp(() => harness = BattleSessionHarness());

  void startRound({required String captainId}) => harness.socket.receive(
    'round:start',
    battleEnvelope('round:start', 2, {
      ...exclusiveRoundStart(),
      'captainId': captainId,
    }),
  );

  group('picking', () {
    testWidgets('the captain taps a list and confirms it; the server answers', (
      tester,
    ) async {
      await pumpLiveExclusiveScreen(tester, harness);
      startRound(captainId: 'p-human');
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.text('Pick this list'), findsOneWidget);
      await tester.tap(find.text('هدافو الدوري'));
      await tester.pump();
      await tester.tap(find.text('Pick this list'));
      await tester.pump(const Duration(milliseconds: 50));

      final sent = harness.socket.sentCommands.last;
      expect(sent.$1, 'exclusive:pick');
      expect(sent.$2['list'], 1);
    });

    testWidgets('a confirm is off until a list is chosen', (tester) async {
      await pumpLiveExclusiveScreen(tester, harness);
      startRound(captainId: 'p-human');
      await tester.pump(const Duration(milliseconds: 50));

      await tester.tap(find.text('Pick this list'), warnIfMissed: false);
      await tester.pump();

      expect(
        harness.socket.sentCommands.where((c) => c.$1 == 'exclusive:pick'),
        isEmpty,
      );
    });

    testWidgets('everyone else sees the lists but cannot pick', (tester) async {
      await pumpLiveExclusiveScreen(tester, harness);
      startRound(captainId: 'p-bot');
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.text('Pick this list'), findsNothing);
      expect(find.text('Bot Karim is the captain'), findsOneWidget);
      await tester.tap(find.text('هدافو الدوري'));
      await tester.pump();
      expect(
        harness.socket.sentCommands.where((c) => c.$1 == 'exclusive:pick'),
        isEmpty,
      );
    });

    testWidgets('the answer counts the server sent are shown', (tester) async {
      await pumpLiveExclusiveScreen(tester, harness);
      startRound(captainId: 'p-human');
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.text('14'), findsOneWidget);
      expect(find.text('9'), findsOneWidget);
      expect(find.text('23'), findsOneWidget);
    });
  });

  group('the reveal', () {
    Future<void> reachReveal(WidgetTester tester) async {
      await pumpLiveExclusiveScreen(tester, harness);
      startRound(captainId: 'p-human');
      harness.socket
        ..receive(
          'exclusive:picked',
          battleEnvelope('exclusive:picked', 3, exclusivePicked()),
        )
        ..receive(
          'round:result',
          battleEnvelope('round:result', 4, exclusiveRoundResult()),
        );
      await tester.pump(const Duration(milliseconds: 50));
    }

    testWidgets('rows come one by one, in the order the server sent', (
      tester,
    ) async {
      await reachReveal(tester);
      expect(find.text('Reveal 0 of 5'), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 650));
      expect(find.text('Reveal 1 of 5'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 650 * 4));
      expect(find.text('Reveal 5 of 5'), findsOneWidget);
    });

    testWidgets('skipping shows every row at once and drops the skip button', (
      tester,
    ) async {
      await reachReveal(tester);

      await tester.tap(find.text('Skip'));
      await tester.pump();

      expect(find.text('Reveal 5 of 5'), findsOneWidget);
      expect(find.text('Skip'), findsNothing);
      expect(find.textContaining('أوين'), findsOneWidget);
    });

    testWidgets('the names nobody wrote stay hidden until the last row', (
      tester,
    ) async {
      await reachReveal(tester);
      expect(find.textContaining('أوين'), findsNothing);

      await tester.pump(const Duration(milliseconds: 650 * 5));
      expect(find.textContaining('أوين'), findsOneWidget);
    });

    testWidgets(
      'a reveal missed in the background shows all rows from the snapshot',
      (tester) async {
        final battle = applyBattleSnapshot(foundBattle(), {
          'status': 'IN_PROGRESS',
          'gameType': 'EXCLUSIVE',
          'mode': 'ROOM',
          'players': [humanPlayerJson, botPlayerJson],
          'currentRound': {
            'roundNo': 2,
            'phase': 'REVEALING',
            'captainId': 'p-bot',
            'order': ['p-human', 'p-bot'],
            ...exclusivePicked()..remove('roundNo'),
            'reveal': exclusiveRevealJson,
          },
          'rounds': <Object>[],
          'scores': <Object>[],
          'seq': 9,
        });
        await pumpExclusiveScreen(
          tester,
          ExclusiveScreen(battle: battle),
          locale: const Locale('en'),
        );

        expect(find.text('Reveal 5 of 5'), findsOneWidget);
        expect(find.text('Skip'), findsNothing);
      },
    );
  });
}
