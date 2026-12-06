import 'dart:math' as math;
import 'dart:ui';

import 'package:the_game/core/design/games/kinetic/kinetic_motion.dart';
import 'package:the_game/core/design/games/kinetic/kinetic_script.dart';
import 'package:the_game/core/design/games/kinetic/props/football_props.dart';
import 'package:the_game/core/design/games/kinetic/word_layout.dart';

/// BUZZ: a ball flies in and strikes the word like a hand slapping the buzzer. The word takes the
/// hit, buzzes, and fires one ring while the ball bounces away: whoever hits first answers.
class BuzzScript extends KineticScript {
  const BuzzScript();

  static const _ballIn = 0.38;
  static const _hit = 0.52;
  static const _ballGone = 0.72;
  static const _settled = 0.80;
  static const _ballRadius = 21.0;

  /// Where the ball touches the word: the B's left side, at mid height.
  Offset _impactOf(WordLayout word) =>
      Offset(word.bounds.left - _ballRadius * 0.7, word.center.dy - 4);

  @override
  LetterPose poseLetter(int index, WordLayout word, double t) {
    final shake = findEnvelopeBetween(t, _hit, _hit + 0.12);
    if (shake == 0) return LetterPose.rest;
    final wave = math.sin(t * 260 + index * 1.9);
    // The letters nearest the hit shake the most.
    final nearness = 1 - index / (word.letters.length + 1);
    return LetterPose(
      offset: Offset(0, wave * 3 * shake * nearness),
      turn: wave * 0.05 * shake * nearness,
    );
  }

  @override
  LetterPose poseWord(double t) {
    if (t < _hit) return LetterPose.rest;
    final release = findProgressBetween(t, _hit, _settled);
    final punch = KineticMotion.settle.transform(release);
    return LetterPose(
      offset: Offset(10 * (1 - punch), 0),
      scale: 0.9 + 0.1 * punch,
    );
  }

  @override
  void paintUnder(Canvas canvas, WordLayout word, double t, Color accent) {
    final flash = 1 - findProgressBetween(t, _hit, 0.84);
    if (t >= _hit && flash > 0) {
      canvas.drawCircle(
        word.center,
        170,
        Paint()
          ..shader = Gradient.radial(word.center, 170, [
            accent.withValues(alpha: 0.3 * flash),
            accent.withValues(alpha: 0),
          ]),
      );
    }
    final light = Offset(word.center.dx, word.bounds.top - 16);
    final isBlinking = t >= _hit && t < _hit + 0.12 && (t * 40).floor().isEven;
    canvas.drawCircle(
      light,
      4,
      Paint()..color = accent.withValues(alpha: isBlinking ? 1 : 0.3),
    );
  }

  @override
  void paintOver(Canvas canvas, WordLayout word, double t, Color accent) {
    _paintBall(canvas, word, t);
    if (t < _hit) return;
    final spread = KineticMotion.snap.transform(
      findProgressBetween(t, _hit, _settled),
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

  /// In on a falling arc, speeding up (wind-up); out again, up and back, fading (snap).
  void _paintBall(Canvas canvas, WordLayout word, double t) {
    if (t < _ballIn || t >= _ballGone) return;
    final impact = _impactOf(word);
    if (t < _hit) {
      final travel = KineticMotion.windUp.transform(
        findProgressBetween(t, _ballIn, _hit),
      );
      final start = impact + const Offset(-130, -70);
      final position = Offset.lerp(start, impact, travel)!;
      final arc = math.sin(travel * math.pi) * -24;
      paintFootball(canvas, position + Offset(0, arc), _ballRadius, travel * 6);
      return;
    }
    final away = KineticMotion.snap.transform(
      findProgressBetween(t, _hit, _ballGone),
    );
    final position = impact + Offset(-70 * away, -55 * away);
    canvas.saveLayer(
      Rect.fromCircle(center: position, radius: _ballRadius * 2),
      Paint()..color = Color.fromRGBO(0, 0, 0, 1 - away),
    );
    paintFootball(
      canvas,
      position,
      _ballRadius * (1 - 0.25 * away),
      6 - away * 3,
    );
    canvas.restore();
  }
}
