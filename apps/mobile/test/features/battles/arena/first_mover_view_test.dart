import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/app/theme.dart';
import 'package:the_game/features/battles/arena/presentation/widgets/first_mover_view.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

import '../support/battle_fixtures.dart';
import '../support/battle_session_harness.dart';
import '../support/battle_types.dart';

/// A GRID battle at rock-paper-scissors (artboards `GridRps`, `GridRpsResult`), its events sent
/// through the fake socket so the screen reads the session the app would have.
void main() {
  late BattleSessionHarness harness;

  setUp(() => harness = BattleSessionHarness());

  Future<void> receive(
    WidgetTester tester,
    String type,
    int seq,
    Map<String, Object?> data,
  ) async {
    harness.socket.receive(type, battleEnvelope(type, seq, data));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
  }

  Future<void> openDuel(WidgetTester tester, Locale locale) async {
    final isAr = locale.languageCode == 'ar';
    tester.view
      ..physicalSize = const Size(780, 1688)
      ..devicePixelRatio = 2;
    addTearDown(tester.view.reset);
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
              return battle == null
                  ? const SizedBox.shrink()
                  : FirstMoverView(battle: battle);
            },
          ),
        ),
      ),
    );
    final players = [
      {
        ...humanPlayerJson,
        'user': {
          'id': 'u-1',
          'displayName': isAr ? 'سفيان' : 'Sofian',
          'username': null,
        },
      },
      {
        ...botPlayerJson,
        'bot': {'displayName': isAr ? 'كريم' : 'Karim'},
      },
    ];
    await receive(tester, 'battle:found', 1, {
      'gameType': 'GRID',
      'mode': 'MATCHMAKING',
      'players': players,
      'youParticipantId': 'p-human',
      'config': {'roundCount': 1},
      'readyDeadlineAt': '2026-11-12T10:00:10.000Z',
    });
    await receive(tester, 'battle:started', 2, {
      'startedAt': serverTime,
      'players': players,
    });
    await receive(tester, 'battle:rps-start', 3, {
      'attempt': 1,
      'pickDeadlineAt': '2026-11-12T10:00:05.000Z',
    });
  }

  Future<void> reveal(
    WidgetTester tester,
    String mine,
    String rivals,
    String? winnerId,
  ) => receive(tester, 'battle:rps-result', 4, {
    'attempt': 1,
    'picks': [
      {'participantId': 'p-human', 'choice': mine, 'auto': false},
      {'participantId': 'p-bot', 'choice': rivals, 'auto': false},
    ],
    'winnerId': winnerId,
    'decidedBy': winnerId == null ? null : 'RPS',
  });

  for (final locale in const [Locale('ar'), Locale('en')]) {
    final lang = locale.languageCode;

    testWidgets('GridRps: a tap sends the throw once and lights it ($lang)', (
      tester,
    ) async {
      await openDuel(tester, locale);
      await tester.tap(find.text(lang == 'ar' ? 'ورقة' : 'Paper'));
      await tester.pump();
      await tester.tap(find.text(lang == 'ar' ? 'حجرة' : 'Rock'));
      // The lit border animates in and the tap's ink fades.
      await tester.pump(const Duration(seconds: 1));

      final picks = harness.socket.sentCommands.where(
        (command) => command.$1 == 'battle:rps-pick',
      );
      expect(
        picks.single.$2,
        allOf(containsPair('attempt', 1), containsPair('choice', 'PAPER')),
      );
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/rps_pick_$lang.png'),
      );
    });

    testWidgets('GridRpsResult: you start ($lang)', (tester) async {
      await openDuel(tester, locale);
      await reveal(tester, 'PAPER', 'ROCK', 'p-human');
      expect(
        find.text(lang == 'ar' ? 'أنت اللي هتبدأ!' : 'You start!'),
        findsOneWidget,
      );
      expect(
        find.text(lang == 'ar' ? 'الورقة بتلف الحجرة.' : 'Paper covers rock.'),
        findsOneWidget,
      );
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/rps_result_win_$lang.png'),
      );
    });
  }

  testWidgets('the rival starts: their throw is lit and named', (tester) async {
    await openDuel(tester, const Locale('ar'));
    await reveal(tester, 'ROCK', 'PAPER', 'p-bot');
    expect(find.text('كريم هيبدأ'), findsOneWidget);
    expect(find.text('الورقة بتلف الحجرة.'), findsOneWidget);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/rps_result_lose_ar.png'),
    );
  });

  testWidgets('a tie says another attempt is coming', (tester) async {
    await openDuel(tester, const Locale('ar'));
    await reveal(tester, 'ROCK', 'ROCK', null);
    expect(find.text('تعادل!'), findsOneWidget);
    expect(find.text('هنلعب تاني…'), findsOneWidget);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/rps_result_tie_ar.png'),
    );
  });
}
