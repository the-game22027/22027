import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/app/theme.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/games/mines/presentation/views/mines_screen.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

import '../../../support/battle_session_harness.dart';
import 'mines_states.dart';

void main() {
  late BattleSessionHarness harness;

  setUp(() => harness = BattleSessionHarness());

  /// Shows [states] one after the other, like server updates of a mounted screen.
  Future<void> pumpMines(
    WidgetTester tester,
    List<BattleState> states, {
    Locale locale = const Locale('ar'),
  }) async {
    tester.view
      ..physicalSize = const Size(780, 1688)
      ..devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final container = await harness.createContainer();
    for (final state in states) {
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: buildNightMatchTheme(),
            locale: locale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: MinesScreen(battle: state),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
    }
  }

  Future<void> expectGolden(String name, Locale locale) => expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('goldens/mines_${name}_${locale.languageCode}.png'),
  );

  testWidgets('no detector when the server did not describe it', (
    tester,
  ) async {
    await pumpMines(tester, [
      minesStateOf(myTurnEvents(), withDetector: false),
    ]);
    expect(find.byKey(const Key('mines-detector-toggle')), findsNothing);
    expect(find.text('دورك'), findsOneWidget);
  });

  for (final locale in const [Locale('ar'), Locale('en')]) {
    final ar = locale.languageCode == 'ar';

    testWidgets('burying in ${locale.languageCode}', (tester) async {
      await pumpMines(tester, [buryingState()], locale: locale);
      if (ar) {
        expect(find.text('ادفن 3 ألغام في السر'), findsOneWidget);
        expect(find.text('ألغامك (2 من 3)'), findsOneWidget);
        expect(find.text('غلط فاضل: 3/3'), findsOneWidget);
      }
      await expectGolden('bury', locale);
    });

    testWidgets('my turn in ${locale.languageCode}', (tester) async {
      await pumpMines(tester, [minesStateOf(myTurnEvents())], locale: locale);
      if (ar) {
        expect(find.text('دورك'), findsOneWidget);
        expect(find.text('إجابات آمنة ≈ 16'), findsOneWidget);
        expect(find.text('كاشف الألغام (−3ث)'), findsOneWidget);
      }
      await expectGolden('my_turn', locale);
    });

    testWidgets('detector armed in ${locale.languageCode}', (tester) async {
      await pumpMines(tester, [minesStateOf(myTurnEvents())], locale: locale);
      await tester.tap(find.byKey(const Key('mines-detector-toggle')));
      await tester.pump();
      if (ar) expect(find.text('إلغاء الكاشف'), findsOneWidget);
      await expectGolden('detector_armed', locale);
    });

    testWidgets('the detector found a mine in ${locale.languageCode}', (
      tester,
    ) async {
      await pumpMines(tester, [
        minesStateOf(myTurnEvents()),
        minesStateOf(detectorMineEvents()),
      ], locale: locale);
      if (ar) {
        expect(
          find.text('نتيجة الكاشف (ليك بس): ده لغم خصمك!'),
          findsOneWidget,
        );
        expect(find.text('الكاشف اتستخدم'), findsOneWidget);
      }
      await expectGolden('detector_mine', locale);
    });

    testWidgets('boom in ${locale.languageCode}', (tester) async {
      await pumpMines(tester, [
        minesStateOf(myTurnEvents()),
        minesStateOf(boomEvents()),
      ], locale: locale);
      if (ar) {
        expect(
          find.text('بوووم! زين الدين زيدان طلع لغم Bot Karim'),
          findsOneWidget,
        );
      }
      await expectGolden('boom', locale);
    });

    testWidgets('the rival\'s turn in ${locale.languageCode}', (tester) async {
      await pumpMines(tester, [
        minesStateOf(myTurnEvents()),
        minesStateOf(rivalTurnEvents()),
      ], locale: locale);
      if (ar) {
        expect(find.text('الوقت خلص عليك.. خسرت قلب'), findsOneWidget);
        expect(find.text('Bot Karim بيكتب إجابته…'), findsOneWidget);
        expect(find.byType(TextField), findsNothing);
      }
      await expectGolden('rival_turn', locale);
    });

    testWidgets('round result in ${locale.languageCode}', (tester) async {
      await pumpMines(tester, [
        minesStateOf(myTurnEvents()),
        minesStateOf(resultEvents()),
      ], locale: locale);
      if (ar) {
        expect(find.text('كسبت الجولة!'), findsOneWidget);
        expect(find.text('Bot Karim خسر آخر قلب في الملعب'), findsOneWidget);
        // The battle's only round: its end screen follows, not another round.
        expect(find.text('الجولة الجاية بتجهز…'), findsNothing);
      }
      await expectGolden('result', locale);
    });
  }
}
