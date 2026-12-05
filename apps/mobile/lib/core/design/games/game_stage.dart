import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/games/game_backdrop.dart';
import 'package:the_game/core/design/games/game_brand.dart';
import 'package:the_game/core/design/games/game_wordmark.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/models/game_type.dart';

/// A game's face: its backdrop, its wordmark and, in a language that writes it differently, its
/// name underneath. [topInset] keeps the words clear of controls laid over the top.
class GameStage extends StatelessWidget {
  const GameStage({
    required this.gameType,
    required this.name,
    this.topInset = 0,
    super.key,
  });

  final GameType gameType;
  final String name;
  final double topInset;

  @override
  Widget build(BuildContext context) {
    final wordmark = findGameBrand(gameType).wordmark;
    final isSameWord = name.toUpperCase() == wordmark;
    return Stack(
      fit: StackFit.expand,
      children: [
        GameBackdrop(gameType: gameType),
        Padding(
          padding: EdgeInsets.only(top: topInset),
          child: LayoutBuilder(
            builder: (context, box) {
              final scale = ((box.maxHeight + topInset) / 210).clamp(0.4, 1.0);
              return Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: GameWordmark(gameType: gameType, scale: scale),
                  ),
                  if (!isSameWord)
                    Text(
                      name,
                      maxLines: 1,
                      softWrap: false,
                      style: context.matchText.label.copyWith(fontSize: 13),
                    ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}
