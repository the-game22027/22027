import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'buzzer_result_states.dart';
import 'buzzer_sample_clues.dart';
import 'buzzer_states.dart';
import 'buzzer_test_app.dart';

/// Each artboard state of البازر, mounted as a screen opened at that moment.
void main() {
  testWidgets('reveal: the clues so far, the buzzer and the server\'s value', (
    tester,
  ) async {
    await pumpBuzzerScreen(tester, revealingBuzzer());
    expect(find.text('اتكشف 3 من 6'), findsOneWidget);
    expect(find.text('16'), findsOneWidget);
    await expectBuzzerGolden('reveal_ar');
  });

  testWidgets('reveal in English', (tester) async {
    await pumpBuzzerScreen(
      tester,
      revealingBuzzer(),
      locale: const Locale('en'),
    );
    await expectBuzzerGolden('reveal_en');
  });

  for (final (locale, clues) in [
    (const Locale('ar'), longHurstClues),
    (const Locale('en'), longHurstCluesEn),
  ]) {
    testWidgets('reveal mid-flow (${locale.languageCode}): the new clue\'s '
        'words fade in after the others, its bar fading out', (tester) async {
      final shown = await pumpBuzzerScreen(
        tester,
        revealingBuzzer(shown: 1, clues: clues),
        locale: locale,
      );
      await tester.pump(const Duration(seconds: 1));
      shown.value = revealingBuzzer(shown: 2, clues: clues);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      await expectBuzzerGolden('reveal_mid_flow_${locale.languageCode}');
    });
  }

  testWidgets('answering: «الإجابة معاك!» settles over the value of a right '
      'answer, and the answer bar is up', (tester) async {
    await pumpBuzzerScreen(tester, buzzedBy('p-human'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('الإجابة معاك!'), findsOneWidget);
    expect(find.textContaining('لو صح تاخد 16 نقطة'), findsOneWidget);
    expect(find.text('مين اللاعب؟'), findsOneWidget);
    await expectBuzzerGolden('answering_ar');
  });

  testWidgets('the rival holds the buzz: mine is off', (tester) async {
    await pumpBuzzerScreen(tester, buzzedBy('p-bot'));
    expect(find.text('Bot Karim داس بازر… بيكتب'), findsOneWidget);
    expect(find.text('الإجابة معاك!'), findsNothing);
    await expectBuzzerGolden('rival_answering_ar');
  });

  testWidgets('the rival was wrong: the buzzer is mine again', (tester) async {
    await pumpBuzzerScreen(tester, wrongBy('p-bot'));
    expect(find.text('Bot Karim داس وقال بيليه… غلط'), findsOneWidget);
    expect(find.text('14'), findsOneWidget);
    await expectBuzzerGolden('rival_wrong_ar');
  });

  testWidgets('I was wrong: locked out for the round, with a red ✕', (
    tester,
  ) async {
    await pumpBuzzerScreen(tester, wrongBy('p-human'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('قلت بيليه… غلط'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('إجابة غلط')), findsOneWidget);
    await expectBuzzerGolden('locked_out_ar');
  });

  testWidgets('the rival got it: their avatar and «جابها!» on one line, '
      'their name under it', (tester) async {
    await pumpBuzzerScreen(
      tester,
      roundOver(winners: ['p-bot'], points: {'p-bot': 14}),
    );
    await tester.pump(const Duration(milliseconds: 800));
    expect(find.text('جابها!'), findsOneWidget);
    final headline = tester.getSize(find.text('جابها!'));
    expect(headline.height, lessThan(60), reason: 'one line, not two');
    await expectBuzzerGolden('round_lost_ar');
  });

  testWidgets('nobody got it', (tester) async {
    await pumpBuzzerScreen(tester, roundOver(winners: [], points: {}));
    expect(find.text('محدش جابها'), findsOneWidget);
  });
}
