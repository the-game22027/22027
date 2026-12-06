import 'dart:math' as math;

import 'package:flutter/painting.dart';
import 'package:the_game/core/design/games/art/art_pen.dart';
import 'package:the_game/core/design/games/game_brand.dart';

/// One letter of a game's word, laid out on the stage. A space has no [painter].
class PlacedLetter {
  const PlacedLetter({
    required this.character,
    required this.painter,
    required this.center,
    required this.size,
  });

  final String character;
  final TextPainter? painter;
  final Offset center;
  final Size size;

  Rect get bounds =>
      Rect.fromCenter(center: center, width: size.width, height: size.height);
}

/// A game's word in its own typeface, one painter per letter so each can move on its own,
/// centred on the stage and shrunk to fit inside the safe zone.
class WordLayout {
  WordLayout._(this.brand, this.letters, this.bounds, this.fontSize);

  /// Lays out [brand]'s word as large as the stage allows: never wider than [maxWidth] and never
  /// bigger than 1.2 times the brand's own size. [letterSpacing] adds a gap between letters, as a
  /// share of the type size (the vault's display keeps each letter in its own slot).
  factory WordLayout.measure(
    GameBrand brand, {
    double maxWidth = 280,
    double letterSpacing = 0,
  }) {
    final largest = brand.size * 1.2;
    final gaps = (brand.wordmark.length - 1) * letterSpacing;
    final widthAtLargest = _measureWidth(brand, largest) + gaps * largest;
    final fontSize = math.min(largest, largest * maxWidth / widthAtLargest);
    final painters = [
      for (final character in brand.wordmark.split(''))
        character == ' ' ? null : _layoutLetter(brand, character, fontSize),
    ];
    final spaceWidth = fontSize * 0.32;
    final widths = [
      for (final painter in painters) painter?.width ?? spaceWidth,
    ];
    final height = painters
        .whereType<TextPainter>()
        .map((p) => p.height)
        .fold(0.0, math.max);
    final gap = letterSpacing * fontSize;
    final total =
        widths.fold(0.0, (sum, width) => sum + width) +
        gap * (widths.length - 1);
    const center = Offset(ArtPen.stageWidth / 2, ArtPen.stageHeight / 2);
    var left = center.dx - total / 2;
    final letters = <PlacedLetter>[];
    for (var index = 0; index < painters.length; index++) {
      letters.add(
        PlacedLetter(
          character: brand.wordmark[index],
          painter: painters[index],
          center: Offset(left + widths[index] / 2, center.dy),
          size: Size(widths[index], height),
        ),
      );
      left += widths[index] + gap;
    }
    return WordLayout._(
      brand,
      letters,
      Rect.fromCenter(center: center, width: total, height: height),
      fontSize,
    );
  }

  final GameBrand brand;
  final List<PlacedLetter> letters;
  final Rect bounds;
  final double fontSize;
  final _standIns = <String, TextPainter>{};

  Offset get center => bounds.center;

  /// Another character in the word's type and size, for a letter that turns into something else
  /// for a moment (a digit on the vault's display). Laid out once, then reused.
  TextPainter findStandInPainter(String character) => _standIns.putIfAbsent(
    character,
    () => _layoutLetter(brand, character, fontSize),
  );

  static double _measureWidth(GameBrand brand, double fontSize) => brand
      .wordmark
      .split('')
      .map(
        (character) => character == ' '
            ? fontSize * 0.32
            : _layoutLetter(brand, character, fontSize).width,
      )
      .fold(0.0, (sum, width) => sum + width);

  static TextPainter _layoutLetter(
    GameBrand brand,
    String character,
    double fontSize,
  ) => TextPainter(
    text: TextSpan(
      text: character,
      style: TextStyle(
        fontFamily: brand.fontFamily,
        fontWeight: brand.fontWeight,
        fontSize: fontSize,
        height: 1,
        color: brand.color,
        shadows: [
          for (final shadow in brand.shadows)
            Shadow(
              color: shadow.color,
              offset: shadow.offset * (fontSize / brand.size),
              blurRadius: shadow.blurRadius * (fontSize / brand.size),
            ),
        ],
      ),
    ),
    textDirection: TextDirection.ltr,
    textScaler: TextScaler.noScaling,
  )..layout();
}
