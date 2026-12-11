/// The haptics vocabulary of `docs/design/sound-and-haptics.md`, one function per word, so every
/// game feels the same. A press plays [playTapHaptic] at once; every other haptic tells a result
/// and plays only when the server's event arrives, never before (CLAUDE.md §2.6).
library;

import 'dart:async';

import 'package:flutter/services.dart';

/// tick: a choice moved (a chip, a day, a cell picked).
void playTickHaptic() => unawaited(HapticFeedback.selectionClick());

/// tap: a button pressed, before the server answers.
void playTapHaptic() => unawaited(HapticFeedback.lightImpact());

/// thud: something happened to me (my turn, the rival took the buzz).
void playThudHaptic() => unawaited(HapticFeedback.mediumImpact());

/// slam: a big moment (the buzz is mine, a match found).
void playSlamHaptic() => unawaited(HapticFeedback.heavyImpact());

/// yes: a right answer or a round won, rising (medium, 90 ms, light).
void playYesHaptic() => unawaited(
  _playTwoImpacts(
    HapticFeedback.mediumImpact,
    const Duration(milliseconds: 90),
    HapticFeedback.lightImpact,
  ),
);

/// no: a wrong answer, or the buzz taken by the other player (heavy, 120 ms, heavy).
void playNoHaptic() => unawaited(
  _playTwoImpacts(
    HapticFeedback.heavyImpact,
    const Duration(milliseconds: 120),
    HapticFeedback.heavyImpact,
  ),
);

Future<void> _playTwoImpacts(
  Future<void> Function() first,
  Duration pause,
  Future<void> Function() second,
) async {
  unawaited(first());
  await Future<void>.delayed(pause);
  unawaited(second());
}
