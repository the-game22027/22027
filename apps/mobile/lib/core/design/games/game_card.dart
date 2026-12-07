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
/// alone on the top half, then its name and one line about it, and a footer with the seats and the
/// (i). Nothing is laid over the scene, and the game's English name is only ever inside the scene
/// (its moving word). The whole card is one button: pressing it sinks the card, scene included.
/// The (i) shows how it plays.
class GameCard extends StatefulWidget {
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
  static const _artHeight = 140.0;

  @override
  State<GameCard> createState() => _GameCardState();
}

class _GameCardState extends State<GameCard> {
  bool _isPressed = false;

  void _setPressed({required bool isPressed}) {
    if (_isPressed != isPressed) setState(() => _isPressed = isPressed);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AnimatedScale(
      scale: _isPressed ? 0.96 : 1,
      duration: const Duration(milliseconds: 110),
      curve: Curves.easeOut,
      child: SizedBox(
        height: GameCard.height,
        child: Material(
          color: NightMatchColors.card,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: NightMatchColors.faintLine),
          ),
          child: Semantics(
            button: true,
            label: l10n.playCardOpenLabel(widget.name),
            // The (i) keeps its own semantics; the card is one button around it.
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: widget.onOpen,
              onTapDown: (_) => _setPressed(isPressed: true),
              onTapUp: (_) => _setPressed(isPressed: false),
              onTapCancel: () => _setPressed(isPressed: false),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(
                        height: GameCard._artHeight,
                        child: GameArt(gameType: widget.gameType),
                      ),
                      const Divider(
                        height: 1,
                        color: NightMatchColors.faintLine,
                      ),
                      Padding(
                        padding: const EdgeInsetsDirectional.fromSTEB(
                          12,
                          8,
                          12,
                          0,
                        ),
                        child: GameCardTitle(
                          gameType: widget.gameType,
                          name: widget.name,
                          showsLogo: false,
                        ),
                      ),
                      Flexible(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Text(
                            describeGameCardHook(widget.gameType, l10n),
                            style: context.matchText.caption.copyWith(
                              fontSize: 11.5,
                              height: 1.45,
                            ),
                          ),
                        ),
                      ),
                      const Spacer(),
                      Padding(
                        padding: const EdgeInsetsDirectional.fromSTEB(
                          12,
                          0,
                          4,
                          2,
                        ),
                        child: Row(
                          children: [
                            GameCardSeatsPill(label: widget.seatsLabel),
                            const Spacer(),
                            GameCardHowToPlayButton(
                              label: l10n.playCardHowToPlayLabel(widget.name),
                              onPressed: widget.onShowHowToPlay,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  // A light over the whole card while it is pressed, the scene too.
                  IgnorePointer(
                    child: AnimatedOpacity(
                      opacity: _isPressed ? 1 : 0,
                      duration: const Duration(milliseconds: 110),
                      child: ColoredBox(
                        color: NightMatchColors.ink.withValues(alpha: 0.08),
                      ),
                    ),
                  ),
                ],
              ),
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
