import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/battles/engine/domain/models/battle_command_result.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/answer_bar.dart';

import '../../../engine/feedback/haptics_recorder.dart';
import '../../../support/battle_session_harness.dart';
import 'buzzer_states.dart';
import 'buzzer_test_app.dart';

/// My press, before and after the server answers (`games-ux-pass.md` §2.2, §2.3, §2.6).
void main() {
  late BattleSessionHarness harness;
  const waitingRing = ValueKey('buzzer-waiting-ring');

  setUp(() => harness = BattleSessionHarness());

  Future<void> receive(WidgetTester tester, List<RawEvent> events) async {
    receiveBuzzerEvents(harness, events);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  testWidgets('a press waits for the server: a turning ring and no stamp, '
      'until round:buzzed names me', (tester) async {
    final haptics = recordHaptics(tester);
    await pumpLiveBuzzer(tester, harness, revealingEvents());
    await tester.tap(find.text('بازر!'));
    await tester.pump();
    await tester.tap(find.text('بازر!'));
    await tester.pump(const Duration(milliseconds: 300));

    expect(
      harness.socket.sentEventNames.where((name) => name == 'round:buzz'),
      hasLength(1),
    );
    expect(find.byKey(waitingRing), findsOneWidget);
    expect(find.text('الإجابة معاك!'), findsNothing);
    expect(haptics, ['lightImpact']);

    await receive(tester, [buzzedEvent('p-human')]);
    expect(find.text('الإجابة معاك!'), findsOneWidget);
    expect(find.byKey(waitingRing), findsNothing);
    expect(haptics, ['lightImpact', 'heavyImpact']);
  });

  testWidgets('holding the buzz opens the keyboard, and the answer goes out', (
    tester,
  ) async {
    await pumpLiveBuzzer(tester, harness, revealingEvents());
    await receive(tester, [buzzedEvent('p-human')]);

    final field = tester.widget<EditableText>(find.byType(EditableText));
    expect(field.focusNode.hasFocus, isTrue);
    expect(tester.testTextInput.isVisible, isTrue);

    await tester.enterText(find.byType(TextField), 'جيف هيرست');
    await tester.testTextInput.receiveAction(TextInputAction.send);
    await tester.pump();
    expect(harness.socket.sentEventNames, contains('round:answer'));
  });

  testWidgets('too late: the rival\'s round:buzzed right after my press', (
    tester,
  ) async {
    final haptics = recordHaptics(tester);
    await pumpLiveBuzzer(tester, harness, revealingEvents());
    await tester.tap(find.text('بازر!'));
    await tester.pump();
    await receive(tester, [buzzedEvent('p-bot')]);

    expect(find.text('Bot Karim سبقك!'), findsOneWidget);
    expect(find.text('الإجابة معاك!'), findsNothing);
    expect(find.byKey(waitingRing), findsNothing);
    expect(haptics, ['lightImpact', 'heavyImpact', 'heavyImpact']);
    await expectBuzzerGolden('too_late_ar');
  });

  testWidgets('too late: the ack BUZZ_TAKEN, then the rival\'s event adds '
      'nothing', (tester) async {
    harness.socket.answerCommand = (event, payload) => event == 'round:buzz'
        ? const BattleCommandRejected('BUZZ_TAKEN')
        : BattleCommandAccepted({...payload, 'accepted': true});
    final haptics = recordHaptics(tester);
    await pumpLiveBuzzer(tester, harness, revealingEvents());
    await tester.tap(find.text('بازر!'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Bot Karim سبقك!'), findsOneWidget);
    expect(haptics, ['lightImpact', 'heavyImpact', 'heavyImpact']);

    await receive(tester, [buzzedEvent('p-bot')]);
    expect(find.text('Bot Karim سبقك!'), findsOneWidget);
    expect(haptics, hasLength(3));
  });

  testWidgets('the rival\'s buzz when I did not press is a thud', (
    tester,
  ) async {
    final haptics = recordHaptics(tester);
    await pumpLiveBuzzer(tester, harness, revealingEvents());
    await receive(tester, [buzzedEvent('p-bot')]);
    expect(haptics, ['mediumImpact']);
    expect(find.text('Bot Karim سبقك!'), findsNothing);
  });

  testWidgets('my wrong answer: the bar shakes switched off, a red ✕ pops '
      'in, then the bar leaves', (tester) async {
    final haptics = recordHaptics(tester);
    await pumpLiveBuzzer(tester, harness, buzzedEvents('p-human'));
    receiveBuzzerEvents(harness, [wrongEvent('p-human')]);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));

    expect(tester.widget<AnswerBar>(find.byType(AnswerBar)).isEnabled, isFalse);
    expect(find.bySemanticsLabel(RegExp('إجابة غلط')), findsOneWidget);
    expect(haptics, ['heavyImpact', 'heavyImpact']);

    await tester.pump(const Duration(milliseconds: 700));
    expect(find.byType(AnswerBar), findsNothing);
    expect(find.text('قلت بيليه… غلط'), findsOneWidget);
  });
}
