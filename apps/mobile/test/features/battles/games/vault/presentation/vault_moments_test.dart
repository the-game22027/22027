import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:the_game/app/theme.dart';
import 'package:the_game/features/battles/battles_providers.dart';
import 'package:the_game/features/battles/engine/presentation/view_models/battle_session_view_model.dart';
import 'package:the_game/features/battles/games/vault/presentation/views/vault_screen.dart';
import 'package:the_game/features/battles/games/vault/presentation/widgets/vault_leak_toast.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';
import '../../../support/battle_fixtures.dart';
import '../../../support/battle_session_harness.dart';

/// Games UX pass §12.1: a leak pops a toast that leaves after 3 seconds, and its slot fills.
void main() {
  testWidgets('a leak shows its toast, fills its slot, and the toast leaves', (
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
              return battle == null
                  ? const SizedBox.shrink()
                  : VaultScreen(battle: battle);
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
      );
    await tester.pump();
    await tester.pump();
    expect(find.byType(VaultLeakToast), findsNothing);

    harness.socket.receive(
      'vault:leak',
      battleEnvelope('vault:leak', 3, {
        'roundNo': 1,
        'position': 2,
        'answer': 11,
        'nextLeakAt': null,
      }),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    final toast = lookupAppLocalizations(const Locale('en')).vaultLeakToast(3);
    expect(find.text(toast), findsOneWidget);
    expect(find.text('= 11'), findsOneWidget, reason: 'its question shows it');

    await tester.pump(const Duration(seconds: 3));
    await tester.pump(const Duration(milliseconds: 400));
    final fade = tester.widget<AnimatedOpacity>(
      find
          .ancestor(
            of: find.text(toast),
            matching: find.byType(AnimatedOpacity),
          )
          .first,
    );
    expect(fade.opacity, 0, reason: 'the toast leaves after 3 seconds');
  });
}
