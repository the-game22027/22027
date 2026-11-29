import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/app/theme.dart';
import 'package:the_game/features/battles/battles_providers.dart';
import 'package:the_game/features/battles/engine/presentation/view_models/battle_session_view_model.dart';
import 'package:the_game/features/battles/games/vault/presentation/views/vault_screen.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

import '../../../support/battle_fixtures.dart';
import '../../../support/battle_session_harness.dart';

void main() {
  testWidgets('types multi-digit answers on keypad and sends vault:try', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(780, 1688)
      ..devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    final harness = BattleSessionHarness();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          battleSocketConnectionProvider.overrideWithValue(harness.socket),
          deviceClockProvider.overrideWithValue(() => harness.deviceNow),
        ],
        child: MaterialApp(
          theme: buildNightMatchTheme(),
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Consumer(
            builder: (context, ref, _) {
              final battle = ref.watch(
                battleSessionProvider.select((s) => s.battle),
              );
              if (battle == null) return const SizedBox.shrink();
              return VaultScreen(battle: battle);
            },
          ),
        ),
      ),
    );

    harness.socket
      ..receive(
        'battle:found',
        battleEnvelope('battle:found', 1, {
          'gameType': 'VAULT',
          'mode': 'MATCHMAKING',
          'players': [humanPlayerJson, botPlayerJson],
          'youParticipantId': 'p-human',
          'config': const <String, Object?>{},
          'readyDeadlineAt': '2026-11-12T10:00:10.000Z',
        }),
      )
      ..receive(
        'round:start',
        battleEnvelope('round:start', 2, {
          'roundNo': 1,
          'gameType': 'VAULT',
          'questions': const ['Q1?', 'Q2?', 'Q3?', 'Q4?'],
          'slotCount': 4,
          'roundDeadlineAt': '2026-11-12T10:02:00.000Z',
          'firstLeakAt': '2026-11-12T10:00:45.000Z',
        }),
      )
      ..receive(
        'vault:leak',
        battleEnvelope('vault:leak', 3, {
          'roundNo': 1,
          'position': 2,
          'answer': 11,
          'nextLeakAt': null,
        }),
      );
    await tester.pump();
    await tester.pump();

    // Slot 0: 7, Next -> Slot 1: 23, Next -> skips leaked slot 2 -> Slot 3: 59, backspace -> 5
    await tester.tap(find.byKey(const Key('vault-key-7')));
    await tester.tap(find.byKey(const Key('vault-key-next')));
    await tester.tap(find.byKey(const Key('vault-key-2')));
    await tester.tap(find.byKey(const Key('vault-key-3')));
    await tester.tap(find.byKey(const Key('vault-key-next')));
    await tester.tap(find.byKey(const Key('vault-key-5')));
    await tester.tap(find.byKey(const Key('vault-key-9')));
    await tester.tap(find.byKey(const Key('vault-key-del')));
    await tester.pump();

    await tester.ensureVisible(find.byKey(const Key('vault-submit')));
    await tester.tap(find.byKey(const Key('vault-submit')));
    await tester.pump();

    final (event, payload) = harness.socket.sentCommands.last;
    expect(event, 'vault:try');
    expect(payload['answers'], [7, 23, 11, 5]);
  });
}
