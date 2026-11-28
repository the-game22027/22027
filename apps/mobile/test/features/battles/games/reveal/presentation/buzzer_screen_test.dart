import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/app/theme.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_socket_status.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/view_models/battle_session_view_model.dart';
import 'package:the_game/features/battles/games/reveal/presentation/views/buzzer_screen.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

import '../../../support/battle_fixtures.dart';
import '../../../support/battle_session_harness.dart';
import 'buzzer_states.dart';

void main() {
  late BattleSessionHarness harness;

  setUp(() => harness = BattleSessionHarness());

  Future<void> pumpBuzzer(
    WidgetTester tester,
    BattleState battle, {
    Locale locale = const Locale('ar'),
  }) async {
    tester.view
      ..physicalSize = const Size(780, 1688)
      ..devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final container = await harness.createContainer();
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: buildNightMatchTheme(),
          locale: locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: BuzzerScreen(battle: battle),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
  }

  /// The screen over a live session fed through the fake socket, so commands go out.
  Future<void> pumpLiveBuzzer(
    WidgetTester tester,
    List<RawEvent> events,
  ) async {
    final container = await harness.createContainer();
    harness.socket.changeStatus(BattleSocketStatus.connected);
    // The clock sync on connect finishes first; a battle arriving during it would be resynced.
    await tester.pump();
    harness.socket.receive(
      'battle:found',
      battleEnvelope('battle:found', 1, buzzerFoundData()),
    );
    for (final (type, seq, data) in events) {
      harness.socket.receive(type, battleEnvelope(type, seq, data));
    }
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: buildNightMatchTheme(),
          locale: const Locale('ar'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: Consumer(
            builder: (context, ref, _) {
              final battle = ref.watch(battleSessionProvider).battle;
              return battle == null
                  ? const SizedBox.shrink()
                  : BuzzerScreen(battle: battle);
            },
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
  }

  Future<void> expectGolden(String name) => expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('goldens/buzzer_$name.png'),
  );

  testWidgets('reveal: the clues so far, the buzzer and the server\'s value', (
    tester,
  ) async {
    await pumpBuzzer(tester, revealingBuzzer());
    expect(find.text('اتكشف 3 من 6'), findsOneWidget);
    expect(find.text('16'), findsOneWidget);
    await expectGolden('reveal_ar');
  });

  testWidgets('a tap on the buzzer sends round:buzz', (tester) async {
    await pumpLiveBuzzer(tester, revealingEvents());
    await tester.tap(find.text('بازر!'));
    await tester.pump();
    expect(harness.socket.sentEventNames, contains('round:buzz'));
  });

  testWidgets(
    'answering: my buzz, the answer bar, the value of a right answer',
    (tester) async {
      await pumpBuzzer(tester, buzzedBy('p-human'));
      expect(find.text('دوست بازر!'), findsOneWidget);
      expect(find.text('مين اللاعب؟'), findsOneWidget);
      await expectGolden('answering_ar');
    },
  );

  testWidgets('sending the typed answer sends round:answer', (tester) async {
    await pumpLiveBuzzer(tester, buzzedEvents('p-human'));
    await tester.enterText(find.byType(TextField), 'جيف هيرست');
    await tester.testTextInput.receiveAction(TextInputAction.send);
    await tester.pump();
    expect(harness.socket.sentEventNames, contains('round:answer'));
  });

  testWidgets('the rival holds the buzz: mine is off', (tester) async {
    await pumpBuzzer(tester, buzzedBy('p-bot'));
    expect(find.text('Bot Karim داس بازر.. بيكتب'), findsOneWidget);
    await tester.tap(find.text('بازر!'));
    await tester.pump();
    expect(harness.socket.sentEventNames, isNot(contains('round:buzz')));
    await expectGolden('rival_answering_ar');
  });

  testWidgets('the rival was wrong: the buzzer is mine again', (tester) async {
    await pumpBuzzer(tester, wrongBy('p-bot'));
    expect(find.text('Bot Karim داس وقال بيليه.. غلط'), findsOneWidget);
    expect(find.text('14'), findsOneWidget);
    await expectGolden('rival_wrong_ar');
  });

  testWidgets('I was wrong: locked out for the round', (tester) async {
    await pumpBuzzer(tester, wrongBy('p-human'));
    expect(find.text('قلت بيليه.. غلط'), findsOneWidget);
    await expectGolden('locked_out_ar');
  });

  testWidgets('I won the round: the server\'s points and the next round', (
    tester,
  ) async {
    await pumpBuzzer(tester, roundOver());
    expect(find.text('صح!'), findsOneWidget);
    expect(find.text('جيف هيرست'), findsOneWidget);
    await expectGolden('result_ar');
  });

  testWidgets('the rival got it', (tester) async {
    await pumpBuzzer(
      tester,
      roundOver(winners: ['p-bot'], points: {'p-bot': 14}),
    );
    expect(find.text('Bot Karim جابها'), findsOneWidget);
    await expectGolden('round_lost_ar');
  });

  testWidgets('nobody got it', (tester) async {
    await pumpBuzzer(tester, roundOver(winners: [], points: {}));
    expect(find.text('محدش جابها'), findsOneWidget);
  });

  testWidgets('reveal in English', (tester) async {
    await pumpBuzzer(tester, revealingBuzzer(), locale: const Locale('en'));
    await expectGolden('reveal_en');
  });
}
