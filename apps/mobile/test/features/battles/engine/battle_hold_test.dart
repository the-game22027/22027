import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/app/theme.dart';
import 'package:the_game/features/battles/arena/presentation/widgets/battle_hold_bar.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

import '../support/battle_fixtures.dart';
import '../support/battle_session_harness.dart';
import '../support/battle_state_helpers.dart';
import '../support/battle_types.dart';

/// Between rounds every player says «نكمل» (`08` §2.5, ADR-0042).
void main() {
  final started = {
    'startedAt': '2026-11-12T10:00:03.000Z',
    'players': [humanPlayerJson, botPlayerJson],
  };
  final hold = {
    'nextRoundNo': 2,
    'deadlineAt': '2026-11-12T10:01:03.000Z',
    'readyParticipantIds': ['p-bot'],
  };

  test('battle:hold shows who is ready, and the next round:start ends it', () {
    final held = applyAll(foundBattle(), [
      event('battle:started', 2, started),
      event('battle:hold', 3, hold),
    ]);
    expect(held.hold?.nextRoundNo, 2);
    expect(held.hold?.readyParticipantIds, {'p-bot'});
    expect(held.hold?.deadlineAt, DateTime.utc(2026, 11, 12, 10, 1, 3));

    final next = applyAll(foundBattle(), [
      event('battle:started', 2, started),
      event('battle:hold', 3, hold),
      event('round:start', 4, {
        'roundNo': 2,
        'gameType': 'BUZZER',
        'answerKind': 'PLAYER',
        'stepCount': 3,
      }),
    ]);
    expect(next.hold, isNull);
  });

  testWidgets('«نكمل» sends battle:continue and shows you as ready', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(780, 1688)
      ..devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final harness = BattleSessionHarness();
    final container = await harness.createContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: buildNightMatchTheme(),
          locale: const Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: Consumer(
            builder: (context, ref, _) {
              final battle = ref.watch(battleSessionProvider).battle;
              final current = battle?.hold;
              return Scaffold(
                body: battle == null || current == null
                    ? const SizedBox.shrink()
                    : Align(
                        alignment: Alignment.bottomCenter,
                        child: BattleHoldBar(battle: battle, hold: current),
                      ),
              );
            },
          ),
        ),
      ),
    );
    Future<void> receive(
      String type,
      int seq,
      Map<String, Object?> data,
    ) async {
      harness.socket.receive(type, battleEnvelope(type, seq, data));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
    }

    await receive('battle:found', 1, {
      'gameType': 'BUZZER',
      'mode': 'MATCHMAKING',
      'players': [humanPlayerJson, botPlayerJson],
      'youParticipantId': 'p-human',
      'config': {'roundCount': 2},
      'readyDeadlineAt': '2026-11-12T10:00:10.000Z',
    });
    await receive('battle:started', 2, started);
    await receive('battle:hold', 3, hold);
    expect(find.text('Ready, next round'), findsOneWidget);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/battle_hold_en.png'),
    );

    await tester.tap(find.text('Ready, next round'));
    await tester.pump(const Duration(milliseconds: 300));

    expect(harness.socket.sentCommands.last.$1, 'battle:continue');
    expect(find.text('Waiting for the others…'), findsOneWidget);
  });
}
