import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/games/game_brand.dart';
import 'package:the_game/core/models/game_type.dart';

/// A game's logo word, left to right in both languages. A long word shrinks to fit; it is never
/// cut. [scale] is 1 on a stage 210 high.
class GameWordmark extends StatelessWidget {
  const GameWordmark({required this.gameType, this.scale = 1, super.key});

  final GameType gameType;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final brand = findGameBrand(gameType);
    Widget word = Text(
      brand.wordmark,
      maxLines: 1,
      softWrap: false,
      textScaler: TextScaler.noScaling,
      textDirection: TextDirection.ltr,
      style: TextStyle(
        fontFamily: brand.fontFamily,
        fontWeight: brand.fontWeight,
        fontSize: brand.size * scale,
        height: 1.1,
        color: brand.color,
        shadows: [
          for (final shadow in brand.shadows)
            Shadow(
              color: shadow.color,
              offset: shadow.offset * scale,
              blurRadius: shadow.blurRadius * scale,
            ),
        ],
      ),
    );
    if (brand.isStamped) {
      word = DecoratedBox(
        decoration: BoxDecoration(
          border: Border.all(color: brand.color, width: 4 * scale),
          borderRadius: BorderRadius.circular(10 * scale),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: 18 * scale,
            vertical: 4 * scale,
          ),
          child: word,
        ),
      );
    }
    if (brand.skew != 0) {
      word = Transform(
        transform: Matrix4.skewX(brand.skew),
        alignment: Alignment.center,
        child: word,
      );
    }
    if (brand.tilt != 0) {
      word = Transform.rotate(angle: brand.tilt, child: word);
    }
    // The padding keeps shadows, slants and frames inside the box that is scaled.
    return ExcludeSemantics(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: 12 * scale,
            vertical: 4 * scale,
          ),
          child: word,
        ),
      ),
    );
  }
}
