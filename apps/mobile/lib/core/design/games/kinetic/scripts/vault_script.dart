import 'dart:ui';

import 'package:the_game/core/design/games/kinetic/kinetic_motion.dart';
import 'package:the_game/core/design/games/kinetic/kinetic_script.dart';
import 'package:the_game/core/design/games/kinetic/word_layout.dart';

/// VAULT: a code display. Every slot flickers through digits, then the slots lock on V, A, U, L,
/// T one after the other, each with a click, and the vault shuts with one bar of light: the game
/// is a code of numbers, found one digit at a time.
class VaultScript extends KineticScript {
  const VaultScript();

  static const _scrambleStart = 0.36;
  static const _firstLock = 0.46;
  static const _lockGap = 0.055;
  static const _digits = '7139052846';

  @override
  double get letterSpacing => 0.16;

  double _lockTimeOf(int index) => _firstLock + index * _lockGap;

  double _shutTime(WordLayout word) =>
      _lockTimeOf(word.letters.length - 1) + 0.04;

  @override
  LetterPose poseLetter(int index, WordLayout word, double t) {
    final lock = _lockTimeOf(index);
    if (t < _scrambleStart || t >= lock + 0.08) return LetterPose.rest;
    if (t < lock) {
      final tick = (t * 34).floor() + index * 3;
      return LetterPose(standIn: _digits[tick % _digits.length], opacity: 0.55);
    }
    final click = KineticMotion.settle.transform(
      findProgressBetween(t, lock, lock + 0.08),
    );
    return LetterPose(scale: 1.18 - 0.18 * click);
  }

  @override
  LetterPose poseWord(double t) => LetterPose.rest;

  @override
  void paintUnder(Canvas canvas, WordLayout word, double t, Color accent) {
    // The display glows in its own green, not the card's steel.
    final display = word.brand.color;
    for (var index = 0; index < word.letters.length; index++) {
      final letter = word.letters[index];
      final slot = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: letter.center,
          width: letter.size.width + word.fontSize * 0.1,
          height: word.bounds.height * 0.86,
        ),
        const Radius.circular(6),
      );
      final sinceLock = t - _lockTimeOf(index);
      final glow = sinceLock >= 0 && sinceLock < 0.12
          ? 1 - sinceLock / 0.12
          : 0.0;
      canvas
        ..drawRRect(slot, Paint()..color = display.withValues(alpha: 0.06))
        ..drawRRect(
          slot,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.2
            ..color = display.withValues(alpha: 0.16 + 0.7 * glow),
        );
    }
  }

  @override
  void paintOver(Canvas canvas, WordLayout word, double t, Color accent) {
    final shut = _shutTime(word);
    if (t < shut) return;
    final grow = KineticMotion.snap.transform(
      findProgressBetween(t, shut, shut + 0.06),
    );
    final fade = 1 - findProgressBetween(t, shut + 0.1, 0.95);
    if (fade <= 0) return;
    final y = word.bounds.bottom + 4;
    final half = word.bounds.width / 2 * grow;
    canvas.drawLine(
      Offset(word.center.dx - half, y),
      Offset(word.center.dx + half, y),
      Paint()
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..color = word.brand.color.withValues(alpha: 0.95 * fade),
    );
  }
}
