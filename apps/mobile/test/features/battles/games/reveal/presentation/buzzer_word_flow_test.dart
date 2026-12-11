import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/app/theme.dart';
import 'package:the_game/features/battles/games/reveal/domain/models/reveal_round.dart';
import 'package:the_game/features/battles/games/reveal/presentation/view_models/buzzer_moment.dart';
import 'package:the_game/features/battles/games/reveal/presentation/widgets/buzzer_question_card.dart';
import 'package:the_game/features/battles/games/reveal/presentation/widgets/buzzer_question_text.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

import 'buzzer_sample_clues.dart';

BuzzerQuestionCard _cardWith(
  int shown, {
  BuzzerRevealFlow flow = BuzzerRevealFlow.running,
}) => BuzzerQuestionCard(
  round: RevealRound(
    roundNo: 1,
    answerKind: const RoundAnswerKind('PLAYER'),
    stepCount: longHurstClues.length,
    revealedClues: longHurstClues.take(shown).toList(),
  ),
  flow: flow,
  revealIntervalMs: 1800,
);

/// The card in the app; set the returned notifier to a new card, as a server event would.
Future<ValueNotifier<BuzzerQuestionCard>> _pumpCard(
  WidgetTester tester,
  BuzzerQuestionCard card, {
  bool isMotionReduced = false,
}) async {
  final shown = ValueNotifier(card);
  await tester.pumpWidget(
    MaterialApp(
      theme: buildNightMatchTheme(),
      locale: const Locale('ar'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(disableAnimations: isMotionReduced),
        child: child!,
      ),
      home: Scaffold(
        body: ValueListenableBuilder(
          valueListenable: shown,
          builder: (context, card, _) => card,
        ),
      ),
    ),
  );
  return shown;
}

/// How visible each word of the question is, in order.
List<double> _readWordOpacities(WidgetTester tester) {
  final text = tester.widget<RichText>(
    find.descendant(
      of: find.byType(BuzzerQuestionText),
      matching: find.byType(RichText),
    ),
  );
  final opacities = <double>[];
  text.text.visitChildren((span) {
    if (span is TextSpan && span.text != null) {
      opacities.add(span.style?.color?.a ?? 1);
    }
    return true;
  });
  return opacities;
}

double _readTextHeight(WidgetTester tester) =>
    tester.getSize(find.byType(BuzzerQuestionText)).height;

void main() {
  // Clue 1 has 4 words, clue 2 has 5.
  const wordsOfFirstClue = 4;

  testWidgets('a new clue\'s words fade in one after another, and the text '
      'never moves while they do', (tester) async {
    final card = await _pumpCard(tester, _cardWith(1));
    await tester.pump(const Duration(seconds: 1));
    expect(_readWordOpacities(tester), everyElement(1.0));

    card.value = _cardWith(2);
    await tester.pump();
    final height = _readTextHeight(tester);
    final samples = <List<double>>[];
    for (var frame = 0; frame < 20; frame++) {
      await tester.pump(const Duration(milliseconds: 50));
      final opacities = _readWordOpacities(tester);
      expect(opacities.take(wordsOfFirstClue), everyElement(1.0));
      final newWords = opacities.skip(wordsOfFirstClue).toList();
      for (var word = 1; word < newWords.length; word++) {
        expect(newWords[word], lessThanOrEqualTo(newWords[word - 1]));
      }
      expect(_readTextHeight(tester), height, reason: 'nothing reflows');
      samples.add(newWords);
    }
    expect(samples.first.first, greaterThan(0));
    expect(samples.first.last, 0, reason: 'the last word waits its turn');
    expect(samples.last, everyElement(1.0));
  });

  testWidgets('a held buzz completes every word within 150 ms', (tester) async {
    final card = await _pumpCard(tester, _cardWith(1));
    await tester.pump(const Duration(seconds: 1));
    card.value = _cardWith(2);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(_readWordOpacities(tester).last, 0);

    card.value = _cardWith(2, flow: BuzzerRevealFlow.paused);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 75));
    expect(_readWordOpacities(tester).last, inExclusiveRange(0, 1));
    await tester.pump(const Duration(milliseconds: 75));
    expect(_readWordOpacities(tester), everyElement(1.0));
  });

  testWidgets('after a wrong answer the next clue flows again', (tester) async {
    final card = await _pumpCard(
      tester,
      _cardWith(2, flow: BuzzerRevealFlow.paused),
    );
    card.value = _cardWith(3, flow: BuzzerRevealFlow.goingOn);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(_readWordOpacities(tester).last, 0);
    await tester.pump(const Duration(seconds: 1));
    expect(_readWordOpacities(tester), everyElement(1.0));
  });

  testWidgets('reduced motion shows a new clue\'s words whole, at once', (
    tester,
  ) async {
    final card = await _pumpCard(tester, _cardWith(1), isMotionReduced: true);
    card.value = _cardWith(2);
    await tester.pump();
    expect(_readWordOpacities(tester), everyElement(1.0));
    expect(_readWordOpacities(tester), hasLength(9));
  });
}
