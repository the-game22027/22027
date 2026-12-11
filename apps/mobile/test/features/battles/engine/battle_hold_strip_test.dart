import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/battles/arena/presentation/widgets/battle_hold_strip_overlay.dart';

import 'battle_hold_pump.dart';

/// Tapping «نكمل» tells the server once, then the pill is «جاهز» and ignores taps.
void main() {
  testWidgets('«نكمل» sends battle:continue once and then stays ready', (
    tester,
  ) async {
    final harness = await pumpBattleHold(
      tester,
      locale: const Locale('en'),
      screenOf: (battle) =>
          BattleHoldOverlay(battle: battle, child: const SizedBox.expand()),
    );
    expect(find.text('Continue'), findsOneWidget);

    await tester.tap(find.text('Continue'));
    await tester.pump();

    expect(
      harness.socket.sentEventNames.where((name) => name == 'battle:continue'),
      ['battle:continue'],
    );
    expect(find.text('Ready'), findsOneWidget);
    expect(find.text('Waiting for the others…'), findsOneWidget);

    await tester.tap(find.text('Ready'), warnIfMissed: false);
    await tester.pump();
    expect(
      harness.socket.sentEventNames.where((name) => name == 'battle:continue'),
      ['battle:continue'],
    );
  });

  testWidgets('after I am ready, one other player is named', (tester) async {
    await pumpBattleHold(
      tester,
      locale: const Locale('en'),
      hold: {
        'nextRoundNo': 2,
        'deadlineAt': '2026-11-12T10:01:03.000Z',
        'readyParticipantIds': ['p-human'],
      },
      screenOf: (battle) =>
          BattleHoldOverlay(battle: battle, child: const SizedBox.expand()),
    );
    expect(find.text('Ready'), findsOneWidget);
    expect(find.text('Waiting for Bot Karim…'), findsOneWidget);
    expect(find.text('Continue'), findsNothing);
    await tester.tap(find.text('Ready'), warnIfMissed: false);
    await tester.pump();
    expect(find.text('Continue'), findsNothing);
  });
}
