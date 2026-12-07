import 'package:flutter/material.dart';
import 'package:the_game/core/design/games/art/game_art.dart';
import 'package:the_game/core/design/games/game_card_hook.dart';
import 'package:the_game/core/design/games/game_card_parts.dart';
import 'package:the_game/core/design/games/game_wordmark.dart';
import 'package:the_game/core/design/games/kinetic/kinetic_scripts.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// One game as a card (artboard `GameCard`, on the play home and in the Squad): its animated scene
/// alone on top, then its logo on its own line, its name and one line about it, and a footer with
/// the seats and the (i). Nothing is laid over the scene. The card opens the game; the (i) shows
/// how it plays.
class GameCard extends StatelessWidget {
  const GameCard({
    required this.gameType,
    required this.name,
    required this.seatsLabel,
    required this.onOpen,
    required this.onShowHowToPlay,
    super.key,
  });

  final GameType gameType;
  final String name;
  final String seatsLabel;
  final VoidCallback onOpen;
  final VoidCallback onShowHowToPlay;

  static const height = 252.0;
  static const _artHeight = 112.0;
  static const _logoLineHeight = 34.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SizedBox(
      height: height,
      child: Material(
        color: NightMatchColors.card,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: NightMatchColors.faintLine),
        ),
        child: Semantics(
          button: true,
          label: l10n.playCardOpenLabel(name),
          // The (i) keeps its own semantics; the card is one button around it.
          child: InkWell(
            onTap: onOpen,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Every scene has the same height, so the cards of a row line up: the game's English
                // name is part of the art block (the moving word, or the logo on the strip under the scene),
                // and the text
                // under it is the Arabic name only.
                SizedBox(
                  height: _artHeight + _logoLineHeight,
                  child: hasMovingWord(gameType)
                      ? GameArt(gameType: gameType)
                      : Column(
                          children: [
                            Expanded(child: GameArt(gameType: gameType)),
                            SizedBox(
                              height: _logoLineHeight,
                              child: Align(
                                alignment: AlignmentDirectional.centerStart,
                                child: Padding(
                                  padding: const EdgeInsetsDirectional.only(
                                    start: 12,
                                  ),
                                  child: GameWordmark(
                                    gameType: gameType,
                                    scale: 0.46,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                ),
                const Divider(height: 1, color: NightMatchColors.faintLine),
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(12, 8, 12, 0),
                  child: GameCardTitle(
                    gameType: gameType,
                    name: name,
                    showsLogo: false,
                  ),
                ),
                Flexible(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text(
                      describeGameCardHook(gameType, l10n),
                      style: context.matchText.caption.copyWith(
                        fontSize: 11.5,
                        height: 1.45,
                      ),
                    ),
                  ),
                ),
                const Spacer(),
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(12, 0, 4, 2),
                  child: Row(
                    children: [
                      GameCardSeatsPill(label: seatsLabel),
                      const Spacer(),
                      GameCardHowToPlayButton(
                        label: l10n.playCardHowToPlayLabel(name),
                        onPressed: onShowHowToPlay,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The logo on its own line (shrunk to fit, never cut) and the game's name under it. A wide card
/// gives the logo a bigger [logoScale] and [logoHeight]. A game whose scene is its moving word
/// shows the name alone.
class GameCardTitle extends StatelessWidget {
  const GameCardTitle({
    required this.gameType,
    required this.name,
    this.logoScale = 0.46,
    this.logoHeight = 34,
    this.showsLogo = true,
    super.key,
  });

  final GameType gameType;
  final String name;
  final double logoScale;
  final double logoHeight;

  /// False where the logo is part of the card's scene and only the name goes under it.
  final bool showsLogo;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (showsLogo && !hasMovingWord(gameType))
        SizedBox(
          height: logoHeight,
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: GameWordmark(gameType: gameType, scale: logoScale),
          ),
        ),
      Text(
        name,
        style: context.matchText.label.copyWith(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: NightMatchColors.ink,
        ),
      ),
    ],
  );
}
