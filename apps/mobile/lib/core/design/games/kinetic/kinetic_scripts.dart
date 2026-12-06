import 'package:flutter/animation.dart';
import 'package:the_game/core/design/game_accents.dart';
import 'package:the_game/core/design/games/game_brand.dart';
import 'package:the_game/core/design/games/kinetic/kinetic_script.dart';
import 'package:the_game/core/design/games/kinetic/kinetic_word_painter.dart';
import 'package:the_game/core/design/games/kinetic/scripts/buzz_script.dart';
import 'package:the_game/core/design/games/kinetic/scripts/imposter_script.dart';
import 'package:the_game/core/design/games/kinetic/scripts/vault_script.dart';
import 'package:the_game/core/design/games/kinetic/word_layout.dart';
import 'package:the_game/core/models/game_type.dart';

/// The game whose word plays it, or null while that game still shows its drawn scene.
KineticScript? findKineticScriptOfGame(GameType gameType) => switch (gameType) {
  GameType.buzzer => const BuzzScript(),
  GameType.vault => const VaultScript(),
  GameType.imposter => const ImposterScript(),
  _ => null,
};

/// True when [gameType]'s scene is its own word playing the game, so the logo is not written a
/// second time under it.
bool hasMovingWord(GameType gameType) =>
    findKineticScriptOfGame(gameType) != null;

/// The painter of [gameType]'s word playing its game at [loop], laid out the way its script
/// wants; null while the game has no script.
KineticWordPainter? buildKineticWordPainterOfGame(
  GameType gameType,
  Animation<double> loop,
) {
  final script = findKineticScriptOfGame(gameType);
  if (script == null) return null;
  return KineticWordPainter(
    word: WordLayout.measure(
      findGameBrand(gameType),
      letterSpacing: script.letterSpacing,
    ),
    script: script,
    accent: findGameAccentColor(gameType),
    loop: loop,
  );
}
