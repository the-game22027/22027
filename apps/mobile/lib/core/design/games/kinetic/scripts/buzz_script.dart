import 'dart:math' as math;
import 'dart:ui';

import 'package:the_game/core/design/games/kinetic/kinetic_motion.dart';
import 'package:the_game/core/design/games/kinetic/kinetic_script.dart';
import 'package:the_game/core/design/games/kinetic/word_layout.dart';

/// BUZZ: the letters buzz in place under a blinking light, the word winds up and fires, and one
/// ring leaves it: whoever buzzes first answers.
class BuzzScript extends KineticScript {
  const BuzzScript();

  static const _buzzStart = 0.40;
  static const _windUpStart = 0.56;
  static const _fire = 0.60;
  static const _settled = 0.82;

  @override
  LetterPose poseLetter(int index, WordLayout word, double t) {
    final shake = findEnvelopeBetween(t, _buzzStart, _fire);
    if (shake == 0) return LetterPose.rest;
    final wave = math.sin(t * 260 + index * 1.9);
    return LetterPose(
      offset: Offset(0, wave * 2.4 * shake),
      turn: wave * 0.035 * shake,
    );
  }

  @override
  LetterPose poseWord(double t) {
    if (t < _windUpStart) return LetterPose.rest;
    if (t < _fire) {
      final pull = KineticMotion.windUp.transform(
        findProgressBetween(t, _windUpStart, _fire),
      );
      return LetterPose(scale: 1 - 0.1 * pull);
    }
    final release = findProgressBetween(t, _fire, _settled);
    return LetterPose(
      scale: 0.9 + 0.1 * KineticMotion.settle.transform(release),
    );
  }

  @override
  void paintUnder(Canvas canvas, WordLayout word, double t, Color accent) {
    final flash = 1 - findProgressBetween(t, _fire, 0.86);
    if (t >= _fire && flash > 0) {
      canvas.drawCircle(
        word.center,
        170,
        Paint()
          ..shader = Gradient.radial(word.center, 170, [
            accent.withValues(alpha: 0.32 * flash),
            accent.withValues(alpha: 0),
          ]),
      );
    }
    final light = Offset(word.center.dx, word.bounds.top - 16);
    canvas.drawCircle(
      light,
      4,
      Paint()..color = accent.withValues(alpha: _lightOpacity(t)),
    );
  }

  /// The light glows at rest, blinks while the word buzzes, burns at the fire and cools down.
  double _lightOpacity(double t) {
    if (t >= _buzzStart && t < _fire) {
      return (t * 40).floor().isEven ? 1 : 0.3;
    }
    if (t >= _fire) return 1 - 0.7 * findProgressBetween(t, _fire, 0.9);
    return 0.3;
  }

  @override
  void paintOver(Canvas canvas, WordLayout word, double t, Color accent) {
    if (t < _fire) return;
    final spread = KineticMotion.snap.transform(
      findProgressBetween(t, _fire, _settled),
    );
    if (spread >= 1) return;
    canvas.drawCircle(
      word.center,
      word.bounds.height * 0.6 + 150 * spread,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3 * (1 - spread) + 0.6
        ..color = accent.withValues(alpha: 0.9 * (1 - spread)),
    );
  }
}
