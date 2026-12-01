import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/app/theme.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_command_result.dart';
import 'package:the_game/features/battles/engine/presentation/view_models/battle_session_view_model.dart';
import 'package:the_game/features/battles/games/radar/presentation/views/radar_screen.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

import '../../support/battle_fixtures.dart';
import '../../support/battle_session_harness.dart';
import 'radar_payloads.dart';

/// A whole round on the live screen: deal, hide, hunt, a reading, a refused name, the scout.
void main() {
  late BattleSessionHarness harness;

  setUp(() => harness = BattleSessionHarness());

  Future<void> pumpLive(WidgetTester tester) async {
    tester.view
      ..physicalSize = const Size(780, 1688)
      ..devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final container = (await tester.runAsync(() async {
      final container = await harness.createContainer();
      await harness.receiveBattleFound(container);
      return container;
    }))!;
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: buildNightMatchTheme(),
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Consumer(
            builder: (context, ref, _) {
              final battle = ref.watch(
                battleSessionProvider.select((session) => session.battle),
              );
              return battle == null
                  ? const SizedBox()
                  : RadarScreen(battle: battle);
            },
          ),
        ),
      ),
    );
  }

  Future<void> receive(
    WidgetTester tester,
    String type,
    int seq,
    Map<String, Object?> data,
  ) async {
    harness.socket.receive(type, battleEnvelope(type, seq, data));
    await tester.pump(const Duration(milliseconds: 50));
  }

  testWidgets(
    'you pick a card, hide it, and the hunt shows your readings and the rival\'s colours',
    (tester) async {
      await pumpLive(tester);
      await receive(tester, 'round:start', 2, radarRoundStart());

      expect(find.textContaining('Hide a player for'), findsOneWidget);
      await tester.tap(find.text('نوير'));
      await tester.pump();
      expect(find.text('You will hide “نوير”'), findsOneWidget);

      await tester.tap(find.text('Hide'));
      await tester.pump(const Duration(milliseconds: 50));
      final hide = harness.socket.sentCommands.last;
      expect(hide.$1, 'radar:hide');
      expect(hide.$2['card'], 1);
      expect(find.textContaining('Waiting for'), findsOneWidget);

      await receive(tester, 'radar:hidden', 3, radarHidden('p-bot'));
      await receive(tester, 'radar:hunt', 4, radarHunt());
      expect(find.text('Find your player'), findsOneWidget);
      expect(find.textContaining('radar · colours only'), findsOneWidget);

      await receive(tester, 'radar:read', 5, radarReadOwn());
      await receive(tester, 'radar:read', 6, radarReadRival());
      expect(find.text('دروجبا'), findsOneWidget);
      expect(find.textContaining('7 guesses'), findsWidgets);
      // The rival's guess shows as colours: its name is nowhere on screen.
      expect(find.textContaining('radar · colours only'), findsOneWidget);
    },
  );

  testWidgets(
    'a name the server does not take shows a notice and spends nothing',
    (tester) async {
      await pumpLive(tester);
      await receive(tester, 'round:start', 2, radarRoundStart());
      await receive(tester, 'radar:hunt', 3, radarHunt());
      harness.socket.answerCommand = (_, _) => const BattleCommandAccepted({
        'accepted': true,
        'data': {'result': 'NOT_IN_RECORDS', 'guessesLeft': 8},
      });

      await tester.enterText(find.byType(TextField), 'someone');
      await tester.tap(find.widgetWithText(FilledButton, 'Guess'));
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.text('That player is not in our records'), findsOneWidget);
      expect(find.textContaining('8 guesses'), findsWidgets);
    },
  );

  testWidgets('the scout is spent once and its tile stays on screen', (
    tester,
  ) async {
    await pumpLive(tester);
    await receive(tester, 'round:start', 2, radarRoundStart());
    await receive(tester, 'radar:hunt', 3, radarHunt());
    harness.socket.answerCommand = (_, _) => const BattleCommandAccepted({
      'accepted': true,
      'data': {
        'axis': 'NATION',
        'value': {'label': 'Senegal'},
      },
    });

    await tester.tap(find.text('Scout'));
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('Scout used'), findsOneWidget);
    expect(find.text('Nation: Senegal'), findsOneWidget);
  });

  testWidgets('a resync mid-hunt rebuilds the hunt screen from the snapshot', (
    tester,
  ) async {
    await pumpLive(tester);
    await receive(tester, 'round:start', 2, radarRoundStart());
    await receive(tester, 'radar:hunt', 3, radarHunt());

    // A snapshot arrives as the reply to battle:resync.
    harness.socket.answerCommand = (event, payload) => event == 'battle:resync'
        ? BattleCommandAccepted({
            'accepted': true,
            'data': {
              'status': 'IN_PROGRESS',
              'gameType': 'RADAR',
              'mode': 'MATCHMAKING',
              'players': [humanPlayerJson, botPlayerJson],
              'currentRound': radarSnapshotRound(),
              'rounds': <Object>[],
              'scores': <Object>[],
              'seq': 9,
            },
          })
        : BattleCommandAccepted({...payload, 'accepted': true});
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('Find your player'), findsOneWidget);
  });
}
