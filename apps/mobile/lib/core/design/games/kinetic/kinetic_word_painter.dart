import 'dart:math' as math;

import 'package:flutter/animation.dart';
import 'package:flutter/rendering.dart';
import 'package:the_game/core/design/games/art/art_pen.dart';
import 'package:the_game/core/design/games/kinetic/kinetic_script.dart';
import 'package:the_game/core/design/games/kinetic/word_layout.dart';

/// Paints a game's word playing its game at the loop's value. The 390 x 200 stage covers the box
/// like the artboard's SVG (`slice`), but never so far that the word is cut: in a box narrower
/// than the word plus a margin, the stage shrinks until the word fits.
class KineticWordPainter extends CustomPainter {
  KineticWordPainter({
    required this.word,
    required this.script,
    required this.accent,
    required this.loop,
  }) : super(repaint: loop);

  final WordLayout word;
  final KineticScript script;
  final Color accent;
  final Animation<double> loop;

  /// The room kept free on each side of the word, in stage points.
  static const _sideMargin = 22.0;

  @override
  void paint(Canvas canvas, Size size) {
    final coverScale = math.max(
      size.width / ArtPen.stageWidth,
      size.height / ArtPen.stageHeight,
    );
    final fitScale = size.width / (word.bounds.width + 2 * _sideMargin);
    final scale = math.min(coverScale, fitScale);
    final t = loop.value;
    canvas
      ..save()
      ..clipRect(Offset.zero & size)
      ..translate(
        (size.width - ArtPen.stageWidth * scale) / 2,
        (size.height - ArtPen.stageHeight * scale) / 2,
      )
      ..scale(scale);
    script.paintUnder(canvas, word, t, accent);
    _paintWord(canvas, t);
    script.paintOver(canvas, word, t, accent);
    canvas.restore();
  }

  void _paintWord(Canvas canvas, double t) {
    final brand = word.brand;
    final wordPose = script.poseWord(t);
    canvas.save();
    _applyPose(canvas, word.center, wordPose);
    if (brand.skew != 0 || brand.tilt != 0) {
      canvas
        ..translate(word.center.dx, word.center.dy)
        ..rotate(brand.tilt)
        ..transform((Matrix4.identity()..setEntry(0, 1, brand.skew)).storage)
        ..translate(-word.center.dx, -word.center.dy);
    }
    if (brand.isStamped) _paintStamp(canvas);
    for (var index = 0; index < word.letters.length; index++) {
      final letter = word.letters[index];
      if (letter.painter == null) continue;
      final pose = script.poseLetter(index, word, t);
      if (pose.opacity <= 0.01) continue;
      final standIn = pose.standIn;
      final painter = standIn == null
          ? letter.painter!
          : word.findStandInPainter(standIn);
      canvas.save();
      _applyPose(canvas, letter.center, pose);
      final topLeft =
          letter.center - Offset(painter.width / 2, painter.height / 2);
      if (pose.opacity < 0.99) {
        canvas.saveLayer(
          letter.bounds.inflate(24),
          Paint()..color = Color.fromRGBO(0, 0, 0, pose.opacity),
        );
        painter.paint(canvas, topLeft);
        canvas.restore();
      } else {
        painter.paint(canvas, topLeft);
      }
      canvas.restore();
    }
    canvas.restore();
  }

  void _applyPose(Canvas canvas, Offset center, LetterPose pose) => canvas
    ..translate(center.dx + pose.offset.dx, center.dy + pose.offset.dy)
    ..rotate(pose.turn)
    ..scale(pose.scale)
    ..translate(-center.dx, -center.dy);

  void _paintStamp(Canvas canvas) {
    final stroke = word.bounds.height * 0.07;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        word.bounds.inflate(word.bounds.height * 0.22),
        Radius.circular(word.bounds.height * 0.18),
      ),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = word.brand.color,
    );
  }

  @override
  bool shouldRepaint(KineticWordPainter oldDelegate) =>
      oldDelegate.word != word ||
      oldDelegate.script != script ||
      oldDelegate.accent != accent;
}
