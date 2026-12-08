import 'dart:ui';

import 'package:the_game/core/design/games/kinetic/word_layout.dart';

/// How one letter, or the whole word, stands at a moment of the loop. Rest is no change.
class LetterPose {
  const LetterPose({
    this.offset = Offset.zero,
    this.scale = 1,
    this.turn = 0,
    this.opacity = 1,
    this.standIn,
  });

  final Offset offset;
  final double scale;

  /// Radians, around the letter's (or word's) centre.
  final double turn;
  final double opacity;

  /// Another character drawn in the letter's place for this moment, or null for the letter.
  final String? standIn;

  static const rest = LetterPose();
}

/// A game's word playing its game (`design/motion/README.md`, "the letters play the game"). The
/// loop runs `t` from 0 to 1; the word rests at the calm frame (0.3, what reduced motion shows)
/// and does its one move between about 0.4 and 0.8. Coordinates are the 390 x 200 stage.
abstract class KineticScript {
  const KineticScript();

  /// The gap between the letters, as a share of the type size.
  double get letterSpacing => 0;

  /// How letter [index] of the word stands at [t].
  LetterPose poseLetter(int index, WordLayout word, double t) =>
      LetterPose.rest;

  /// How the whole word stands at [t].
  LetterPose poseWord(double t) => LetterPose.rest;

  /// What the letters play on, drawn under them.
  void paintUnder(Canvas canvas, WordLayout word, double t, Color accent) {}

  /// The one peak, drawn over the word.
  void paintOver(Canvas canvas, WordLayout word, double t, Color accent) {}
}
