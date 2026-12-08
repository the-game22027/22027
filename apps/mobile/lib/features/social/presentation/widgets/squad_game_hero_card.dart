import 'package:flutter/material.dart';
import 'package:the_game/core/design/games/art/game_art.dart';
import 'package:the_game/core/design/games/game_brand.dart';
import 'package:the_game/core/design/games/game_card.dart';
import 'package:the_game/core/design/games/game_card_parts.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/features/social/presentation/widgets/squad_game_card_parts.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// A party game as a wide card (artboard `SquadGamesNext`: UNDERCOVER, IMPOSTER, SOLO): its scene
/// alone on top, as on the play home, then the logo, name and hook, and a footer with the seats,
/// whether the picked group fits, and the (i). Nothing is laid over the scene.
class SquadGameHeroCard extends StatelessWidget {
  const SquadGameHeroCard({
    required this.gameType,
    required this.name,
    required this.hook,
    required this.minPlayers,
    required this.maxPlayers,
    required this.playerCount,
    required this.onOpen,
    required this.onShowHowToPlay,
    super.key,
  });

  final GameType gameType;
  final String name;
  final String hook;
  final int minPlayers;
  final int maxPlayers;
  final int playerCount;
  final VoidCallback onOpen;
  final VoidCallback onShowHowToPlay;

  static const _artHeight = 128.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final fit = describeSquadGameFit(
      playerCount: playerCount,
      minPlayers: minPlayers,
      maxPlayers: maxPlayers,
      l10n: l10n,
    );
    return Material(
      color: NightMatchColors.card,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: fit.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            button: true,
            label: l10n.playCardOpenLabel(name),
            excludeSemantics: true,
            child: InkWell(
              onTap: onOpen,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    height: _artHeight,
                    child: GameArt(gameType: gameType),
                  ),
                  const Divider(height: 1, color: NightMatchColors.faintLine),
                  Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      14,
                      10,
                      14,
                      0,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        GameCardTitle(
                          gameType: gameType,
                          name: name,
                          logoScale: 0.52,
                          logoHeight: 38,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          hook,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: context.matchText.body.copyWith(
                            fontSize: 12.5,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(14, 6, 4, 4),
            child: Row(
              children: [
                GameCardSeatsPill(label: '$minPlayers–$maxPlayers'),
                const SizedBox(width: 6),
                SquadGameFitChip(fit: fit),
                const Spacer(),
                GameCardHowToPlayButton(
                  key: Key('squad-guide-${findGameBrand(gameType).wordmark}'),
                  label: l10n.playCardHowToPlayLabel(name),
                  onPressed: onShowHowToPlay,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
