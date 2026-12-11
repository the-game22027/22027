import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/battles/games/reveal/presentation/view_models/buzzer_word_schedule.dart';

void main() {
  test('a clue\'s words share 70 % of the interval, 60 to 160 ms apart', () {
    expect(BuzzerWordSchedule.findGapBetweenWords(5, 1800), 160);
    expect(BuzzerWordSchedule.findGapBetweenWords(20, 1800), 63);
    expect(BuzzerWordSchedule.findGapBetweenWords(40, 1800), 60);
    expect(BuzzerWordSchedule.findGapBetweenWords(5, null), 160);
  });

  test('words come in order, even when a clue arrives before the last one '
      'finished', () {
    final schedule = BuzzerWordSchedule()
      ..flowNewClues(['a b c'], nowMs: 0, revealIntervalMs: 1800)
      ..flowNewClues(['a b c', 'd e'], nowMs: 100, revealIntervalMs: 1800);
    final starts = [for (final word in schedule.words) word.startMs];
    expect(starts, [0, 160, 320, 480, 640]);
    expect(schedule.isSettledAt(640 + BuzzerWordSchedule.wordFadeMs), isTrue);
  });

  test(
    'a held buzz shows every word within 150 ms, each from where it was',
    () {
      final schedule = BuzzerWordSchedule()
        ..flowNewClues(['a b c d'], nowMs: 0, revealIntervalMs: 1800);
      final before = [
        for (final word in schedule.words) word.findOpacityAt(200),
      ];

      schedule.completeAllWords(nowMs: 200);
      final after = [
        for (final word in schedule.words) word.findOpacityAt(200),
      ];
      for (final (index, opacity) in before.indexed) {
        expect(after[index], closeTo(opacity, 1e-9), reason: 'no jump');
      }
      expect(schedule.isSettledAt(349), isFalse);
      expect(schedule.isSettledAt(350), isTrue);
    },
  );

  test(
    'a clue\'s bar fades as its words come in, and goes at the next clue',
    () {
      final schedule = BuzzerWordSchedule()
        ..flowNewClues(['a b'], nowMs: 0, revealIntervalMs: 1800);
      expect(schedule.findBarOpacityOfClue(0, 0), 1);
      expect(schedule.findBarOpacityOfClue(0, 200), inExclusiveRange(0, 1));
      expect(schedule.findBarOpacityOfClue(0, 1000), 0);
      expect(schedule.fadingBarClues, [0]);

      schedule.flowNewClues(['a b', 'c'], nowMs: 1000, revealIntervalMs: 1800);
      expect(schedule.fadingBarClues, [1]);
    },
  );

  test('a screen opened mid-round shows what is out at once', () {
    final schedule = BuzzerWordSchedule()..showNewCluesAtOnce(['a b', 'c']);
    expect(schedule.words, hasLength(3));
    expect(schedule.isSettledAt(0), isTrue);
    expect(schedule.fadingBarClues, isEmpty);
  });
}
