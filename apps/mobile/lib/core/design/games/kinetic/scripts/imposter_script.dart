import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';

import 'package:the_game/core/design/games/kinetic/kinetic_motion.dart';
import 'package:the_game/core/design/games/kinetic/kinetic_script.dart';
import 'package:the_game/core/design/games/kinetic/props/football_props.dart';
import 'package:the_game/core/design/games/kinetic/word_layout.dart';

/// IMPOSTER: one letter starts to shake, every other letter leans away from it, it fills in, and
/// the referee shows it the red card: everyone knows the player but one, and the room finds who.
class ImposterScript extends KineticScript {
  const ImposterScript();

  /// The S: the one the room suspects.
  static const _suspect = 4;
  static const _shakeStart = 0.38;
  static const _leanStart = 0.50;
  static const _caught = 0.58;
  static const _releaseStart = 0.80;
  static const _released = 0.90;

  double _leanOf(double t) {
    if (t < _leanStart || t >= _released) return 0;
    if (t < _releaseStart) {
      return KineticMotion.snap.transform(
        findProgressBetween(t, _leanStart, _caught),
      );
    }
    return 1 -
        KineticMotion.snap.transform(
          findProgressBetween(t, _releaseStart, _released),
        );
  }

  @override
  LetterPose poseLetter(int index, WordLayout word, double t) {
    if (index == _suspect) {
      final shake = findEnvelopeBetween(t, _shakeStart, _releaseStart);
      final caught = t >= _caught && t < _released
          ? KineticMotion.settle.transform(
              findProgressBetween(t, _caught, _caught + 0.1),
            )
          : 1.0;
      return LetterPose(
        turn: math.sin(t * 300) * 0.09 * shake,
        scale: 1.14 - 0.14 * caught,
      );
    }
    final lean = _leanOf(t);
    if (lean == 0) return LetterPose.rest;
    final distance = index - _suspect;
    final weight = 1 / math.sqrt(distance.abs());
    final side = distance.sign.toDouble();
    return LetterPose(
      offset: Offset(side * 9 * lean * weight, 0),
      turn: side * 0.2 * lean * weight,
      opacity: 1 - 0.35 * lean,
    );
  }

  @override
  void paintUnder(Canvas canvas, WordLayout word, double t, Color accent) {
    final light = _leanOf(t);
    if (light == 0) return;
    final suspect = word.letters[_suspect];
    final pose = poseLetter(_suspect, word, t);
    canvas
      ..save()
      ..translate(suspect.center.dx, suspect.center.dy)
      ..rotate(pose.turn)
      ..scale(pose.scale);
    canvas.drawCircle(
      Offset.zero,
      suspect.size.height * 0.9,
      Paint()
        ..shader = ui.Gradient.radial(Offset.zero, suspect.size.height * 0.9, [
          accent.withValues(alpha: 0.28 * light),
          accent.withValues(alpha: 0),
        ]),
    );
    // The same letter, solid: the outline fills in when the room has found it.
    final solid = _findSolidPainter(suspect.character, word.fontSize, accent);
    canvas.saveLayer(
      Rect.fromCircle(center: Offset.zero, radius: suspect.size.height),
      Paint()..color = Color.fromRGBO(0, 0, 0, light),
    );
    solid.paint(canvas, Offset(-solid.width / 2, -solid.height / 2));
    canvas
      ..restore()
      ..restore();
  }

  /// The peak: the referee's red card goes up over the S, held there, then down.
  @override
  void paintOver(Canvas canvas, WordLayout word, double t, Color accent) {
    if (t < _caught - 0.02 || t >= _released) return;
    final suspect = word.letters[_suspect];
    final up = KineticMotion.snap.transform(
      findProgressBetween(t, _caught - 0.02, _caught + 0.04),
    );
    final down = KineticMotion.windUp.transform(
      findProgressBetween(t, _releaseStart, _released),
    );
    final swing = KineticMotion.settle.transform(
      findProgressBetween(t, _caught - 0.02, _caught + 0.12),
    );
    final width = suspect.size.width * 0.85;
    final raised = suspect.bounds.top - width * 0.45;
    final lowered = suspect.bounds.top + width * 1.2;
    paintRefereeCard(
      canvas,
      Offset(
        suspect.center.dx + suspect.size.width * 0.5,
        lowered + (raised - lowered) * up + 30 * down,
      ),
      width,
      -0.45 + 0.6 * swing,
      opacity: up * (1 - down),
    );
  }
}

final _solidPainters = <String, TextPainter>{};

TextPainter _findSolidPainter(String character, double fontSize, Color color) =>
    _solidPainters.putIfAbsent(
      '$character $fontSize $color',
      () => TextPainter(
        text: TextSpan(
          text: character,
          style: TextStyle(
            fontFamily: 'Bungee',
            fontSize: fontSize,
            height: 1,
            color: color,
          ),
        ),
        textDirection: TextDirection.ltr,
        textScaler: TextScaler.noScaling,
      )..layout(),
    );
