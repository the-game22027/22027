import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/core/design/components/player_avatar.dart';
import 'package:the_game/features/battles/arena/presentation/widgets/battle_hold_strip_overlay.dart';

import '../support/battle_fixtures.dart';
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

  testWidgets('a screen reader can press «نكمل»', (tester) async {
    final semantics = tester.ensureSemantics();
    final harness = await pumpBattleHold(
      tester,
      locale: const Locale('en'),
      screenOf: (battle) =>
          BattleHoldOverlay(battle: battle, child: const SizedBox.expand()),
    );
    final button = find.semantics.byLabel('Continue');
    expect(button, containsSemantics(isButton: true, hasTapAction: true));

    tester.semantics.tap(button);
    await tester.pump();
    expect(harness.socket.sentEventNames, contains('battle:continue'));
    semantics.dispose();
  });

  testWidgets('a full room of 8 fits a small phone', (tester) async {
    await pumpBattleHold(
      tester,
      locale: const Locale('ar'),
      size: const Size(320, 640),
      players: [
        humanPlayerJson,
        for (var seat = 2; seat <= 8; seat++)
          {
            ...humanPlayerJson,
            'participantId': 'p-$seat',
            'user': {'id': 'u-$seat', 'displayName': 'Player $seat'},
          },
      ],
      screenOf: (battle) =>
          BattleHoldOverlay(battle: battle, child: const SizedBox.expand()),
    );
    expect(tester.takeException(), isNull);
    expect(find.byType(PlayerAvatar), findsNWidgets(3));
    expect(find.text('+5'), findsOneWidget);
  });
}
