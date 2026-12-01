import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:the_game/app/theme.dart';
import 'package:the_game/core/routing/app_routes.dart';
import 'package:the_game/features/battles/arena/presentation/widgets/first_mover_view.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

import '../support/battle_fixtures.dart';
import '../support/battle_session_harness.dart';
import '../support/battle_types.dart';

/// The way out of a running battle: a small icon in the bar, a question, then the forfeit.
void main() {
  late BattleSessionHarness harness;

  setUp(() => harness = BattleSessionHarness());

  /// A route animates over several frames; `pumpAndSettle` would never return, the world is alive.
  Future<void> settle(WidgetTester tester) async {
    for (var frame = 0; frame < 8; frame++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> openBattle(WidgetTester tester) async {
    tester.view
      ..physicalSize = const Size(780, 1688)
      ..devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final container = await harness.createContainer();
    addTearDown(container.dispose);
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, _) => Consumer(
            builder: (context, ref, _) {
              final battle = ref.watch(battleSessionProvider).battle;
              return battle == null
                  ? const Text('out')
                  : FirstMoverView(battle: battle);
            },
          ),
        ),
        GoRoute(
          path: AppRoutes.play,
          builder: (context, _) => const Text('arena'),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          routerConfig: router,
          theme: buildNightMatchTheme(),
          locale: const Locale('ar'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
        ),
      ),
    );
    final players = [humanPlayerJson, botPlayerJson];
    for (final (type, seq, data) in [
      (
        'battle:found',
        1,
        {
          'gameType': 'GRID',
          'mode': 'MATCHMAKING',
          'players': players,
          'youParticipantId': 'p-human',
          'config': {'roundCount': 1},
          'readyDeadlineAt': '2026-11-12T10:00:10.000Z',
        },
      ),
      ('battle:started', 2, {'startedAt': serverTime, 'players': players}),
    ]) {
      harness.socket.receive(type, battleEnvelope(type, seq, data));
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  testWidgets('keeping on playing sends nothing', (tester) async {
    await openBattle(tester);
    await tester.tap(find.byTooltip('اخرج من الماتش'));
    await settle(tester);
    expect(find.text('تخرج من الماتش؟'), findsOneWidget);
    await tester.tap(find.text('كمّل اللعب'));
    await settle(tester);
    expect(harness.socket.sentEventNames, isNot(contains('battle:forfeit')));
    expect(find.text('out'), findsNothing);
  });

  testWidgets('leaving forfeits the battle and drops it from the session', (
    tester,
  ) async {
    await openBattle(tester);
    await tester.tap(find.byTooltip('اخرج من الماتش'));
    await settle(tester);
    await tester.tap(find.text('اخرج'));
    await settle(tester);
    expect(harness.socket.sentEventNames, contains('battle:forfeit'));
    expect(find.text('arena'), findsOneWidget);
  });
}
