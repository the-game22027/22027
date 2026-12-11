import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/app/theme.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

import '../support/battle_fixtures.dart';
import '../support/battle_session_harness.dart';
import '../support/battle_types.dart';

/// A phone-width surface and a hold already on screen. The device clock is
/// 2026-11-12 10:00:00 UTC, the same instant the harness uses.
Future<BattleSessionHarness> pumpBattleHold(
  WidgetTester tester, {
  required Locale locale,
  required Widget Function(BattleState battle) screenOf,
  Map<String, Object?>? hold,
  FakeViewPadding padding = FakeViewPadding.zero,
  List<Map<String, Object?>> players = const [humanPlayerJson, botPlayerJson],
  Size size = const Size(390, 844),
}) async {
  tester.view
    ..physicalSize = size * 2
    ..devicePixelRatio = 2
    ..padding = padding
    ..viewPadding = padding
    ..viewInsets = FakeViewPadding.zero;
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
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Consumer(
          builder: (context, ref, _) {
            final battle = ref.watch(battleSessionProvider).battle;
            if (battle?.hold == null) return const SizedBox.shrink();
            return screenOf(battle!);
          },
        ),
      ),
    ),
  );
  await _receive(tester, harness, 'battle:found', 1, {
    'gameType': 'BUZZER',
    'mode': 'MATCHMAKING',
    'players': players,
    'youParticipantId': 'p-human',
    'config': {'roundCount': 2},
    'readyDeadlineAt': '2026-11-12T10:00:10.000Z',
  });
  await _receive(tester, harness, 'battle:started', 2, {
    'startedAt': '2026-11-12T10:00:03.000Z',
    'players': players,
  });
  await _receive(
    tester,
    harness,
    'battle:hold',
    3,
    hold ??
        {
          'nextRoundNo': 2,
          'deadlineAt': '2026-11-12T10:01:03.000Z',
          'readyParticipantIds': ['p-bot'],
        },
  );
  // The strip is built on the frame that applies battle:hold, so its entrance
  // (200 ms) still sits at the start. One more frame lets it finish.
  await tester.pump(const Duration(milliseconds: 250));
  return harness;
}

Future<void> _receive(
  WidgetTester tester,
  BattleSessionHarness harness,
  String type,
  int seq,
  Map<String, Object?> data,
) async {
  harness.socket.receive(type, battleEnvelope(type, seq, data));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
}
