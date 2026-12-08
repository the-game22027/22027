import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/app/theme.dart';
import 'package:the_game/features/battles/engine/presentation/view_models/battle_session_view_model.dart';
import 'package:the_game/features/battles/games/forged/presentation/views/forged_screen.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

import '../../support/battle_fixtures.dart';
import '../../support/battle_session_harness.dart';
import 'forged_payloads.dart';
import 'forged_reveal_fixtures.dart';
import 'forged_screen_fixtures.dart';

/// The live screen on a real session fed by the fake socket: commands reach
/// `harness.socket`, and the round comes from server events.
Future<BattleSessionHarness> pumpLiveForgedScreen(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
}) async {
  final harness = BattleSessionHarness();
  tester.view
    ..physicalSize = const Size(780, 1688)
    ..devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  final container = (await tester.runAsync(() async {
    final container = await harness.createContainer();
    harness.socket.receive(
      'battle:found',
      battleEnvelope('battle:found', 1, {
        'gameType': 'FORGED',
        'mode': 'MATCHMAKING',
        'players': [humanPlayerJson, botPlayerJson],
        'youParticipantId': 'p-human',
        'config': {'roundCount': 3, 'forgeMs': 25000, 'investigateMs': 35000},
        'readyDeadlineAt': '2026-11-12T10:00:10.000Z',
      }),
    );
    await pumpEventQueue();
    return container;
  }))!;
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: buildNightMatchTheme(),
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Consumer(
          builder: (context, ref, _) {
            final battle = ref.watch(
              battleSessionProvider.select((session) => session.battle),
            );
            return battle == null
                ? const SizedBox()
                : ForgedScreen(battle: battle);
          },
        ),
      ),
    ),
  );
  return harness;
}

Future<void> receiveForgedEvent(
  WidgetTester tester,
  BattleSessionHarness harness,
  String type,
  int seq,
  Map<String, Object?> data,
) async {
  harness.socket.receive(type, battleEnvelope(type, seq, data));
  await tester.pump(const Duration(milliseconds: 50));
}

/// `round:start` then `forged:forge` with the sample card in the viewer's language.
Future<void> startForgedSampleRound(
  WidgetTester tester,
  BattleSessionHarness harness, {
  required bool isArabic,
}) async {
  await receiveForgedEvent(
    tester,
    harness,
    'round:start',
    2,
    forgedRoundStart(),
  );
  await receiveForgedEvent(tester, harness, 'forged:forge', 3, {
    'roundNo': 1,
    'card': forgedCardJson(forgedSampleCard(isArabic)),
    'forgeableSlotIds': forgedSampleForgeableSlotIds,
    'forgeDeadlineAt': '2026-11-12T10:00:14.000Z',
  });
}
