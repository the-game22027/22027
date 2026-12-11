import 'dart:math' as math;

import 'package:flutter/animation.dart';

/// One word of the question and when it fades in, on the frame clock (ms).
class ScheduledWord {
  ScheduledWord({
    required this.text,
    required this.clueIndex,
    required this.startMs,
    required this.endMs,
  });

  final String text;

  /// The clue (0-based) the word belongs to.
  final int clueIndex;
  double startMs;

  /// When it is fully shown.
  double endMs;

  /// Frame times are large numbers; a word due within a microsecond counts as shown.
  static const _oneMicrosecondInMs = 0.001;

  /// How far its fade has gone at [nowMs], from 0 (hidden) to 1 (fully shown).
  double findProgressAt(double nowMs) {
    if (nowMs >= endMs - _oneMicrosecondInMs) return 1;
    if (nowMs <= startMs) return 0;
    return (nowMs - startMs) / (endMs - startMs);
  }

  double findOpacityAt(double nowMs) =>
      Curves.easeOut.transform(findProgressAt(nowMs));
}

/// When each word of the question fades in (`games-ux-pass.md` §2.1). A new clue's words are
/// spread over about 70 % of the reveal interval, 60 to 160 ms apart, and each fades in over
/// 260 ms, so the text has finished before the next clue arrives. Only opacities change, never
/// the words, so the card lays the text out once per clue.
class BuzzerWordSchedule {
  static const wordFadeMs = 260.0;
  static const shortestGapMs = 60.0;
  static const longestGapMs = 160.0;
  static const shareOfIntervalForWords = 0.7;

  /// When someone holds the buzz, every word the server sent shows within this time.
  static const completeWithinMs = 150.0;

  final List<ScheduledWord> words = [];

  /// Clues whose words came in flowing: each one's grey bar fades out as its words fade in, and
  /// stays (empty) until the next clue changes the layout anyway.
  final List<int> fadingBarClues = [];
  int _clueCount = 0;

  int get clueCount => _clueCount;

  void clear() {
    words.clear();
    fadingBarClues.clear();
    _clueCount = 0;
  }

  /// Shows the words of every clue it does not hold yet at once: a screen opened mid-round, or
  /// reduced motion.
  void showNewCluesAtOnce(List<String> clues) {
    for (var clue = _clueCount; clue < clues.length; clue++) {
      for (final word in splitClueIntoWords(clues[clue])) {
        words.add(
          ScheduledWord(
            text: word,
            clueIndex: clue,
            startMs: double.negativeInfinity,
            endMs: double.negativeInfinity,
          ),
        );
      }
    }
    _clueCount = clues.length;
  }

  /// Lets the words of every clue it does not hold yet fade in one after another, from [nowMs]
  /// or after the last word still waiting, so the words never come out of order.
  void flowNewClues(
    List<String> clues, {
    required double nowMs,
    int? revealIntervalMs,
  }) {
    fadingBarClues.removeWhere(
      (clue) => findBarOpacityOfClue(clue, nowMs) <= 0,
    );
    for (var clue = _clueCount; clue < clues.length; clue++) {
      final clueWords = splitClueIntoWords(clues[clue]);
      final gapMs = findGapBetweenWords(clueWords.length, revealIntervalMs);
      var startMs = words.isEmpty
          ? nowMs
          : math.max(nowMs, words.last.startMs + gapMs);
      for (final word in clueWords) {
        words.add(
          ScheduledWord(
            text: word,
            clueIndex: clue,
            startMs: startMs,
            endMs: startMs + wordFadeMs,
          ),
        );
        startMs += gapMs;
      }
      fadingBarClues.add(clue);
    }
    _clueCount = clues.length;
  }

  /// Every word shows by [nowMs] + 150 ms, each going on from where its fade is: someone holds
  /// the buzz, and the server counts every clue it sent as revealed.
  void completeAllWords({required double nowMs}) {
    for (final word in words) {
      final progress = word.findProgressAt(nowMs);
      if (progress >= 1) continue;
      word
        ..endMs = nowMs + completeWithinMs
        ..startMs = word.endMs - completeWithinMs / (1 - progress);
    }
  }

  /// How much of clue [clueIndex]'s grey bar is left at [nowMs]: 1 before its first word
  /// starts, 0 once all its words are in.
  double findBarOpacityOfClue(int clueIndex, double nowMs) {
    final clueWords = words.where((word) => word.clueIndex == clueIndex);
    if (clueWords.isEmpty) return 0;
    final shown = clueWords.fold(
      0.0,
      (sum, word) => sum + word.findOpacityAt(nowMs),
    );
    return 1 - shown / clueWords.length;
  }

  bool isSettledAt(double nowMs) =>
      words.every((word) => word.findProgressAt(nowMs) >= 1);

  /// The pause between two words of a clue of [wordCount] words.
  static double findGapBetweenWords(int wordCount, int? revealIntervalMs) {
    if (revealIntervalMs == null || wordCount <= 0) return longestGapMs;
    final spreadMs = revealIntervalMs * shareOfIntervalForWords;
    return (spreadMs / wordCount).clamp(shortestGapMs, longestGapMs);
  }
}

List<String> splitClueIntoWords(String clue) => [
  for (final word in clue.split(RegExp(r'\s+')))
    if (word.isNotEmpty) word,
];
