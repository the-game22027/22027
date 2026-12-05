import 'package:flutter/material.dart';
import 'package:the_game/core/design/games/art/game_art.dart';
import 'package:the_game/core/design/games/game_wordmark.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/features/battles/arena/presentation/widgets/game_card_hook.dart';
import 'package:the_game/features/battles/arena/presentation/widgets/game_card_parts.dart';
import 'package:the_game/features/battles/games/shared/domain/models/game_catalog.dart';
import 'package:the_game/features/battles/games/shared/presentation/widgets/game_guide.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// One game on the play home (artboard `GameCard`): its animated scene alone on top, then its logo
/// on its own line, its name and one line about it, and a footer with the seats and the (i).
/// Nothing is laid over the scene. The card opens the game's setup; the (i) shows how it plays.
class GameCard extends StatelessWidget {
  const GameCard({
    required this.gameType,
    required this.onOpen,
    required this.onShowHowToPlay,
    super.key,
  });

  final GameType gameType;
  final VoidCallback onOpen;
  final VoidCallback onShowHowToPlay;

  static const height = 252.0;
  static const _artHeight = 112.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final guide = describeGameGuide(gameType, l10n);
    return SizedBox(
      height: height,
      child: Material(
        color: NightMatchColors.card,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: NightMatchColors.faintLine),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Semantics(
                button: true,
                label: l10n.playCardOpenLabel(guide.name),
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
                          gameType: gameType,
                          name: guide.name,
                        ),
                      ),
                      Flexible(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Text(
                            describeGameCardHook(gameType, l10n),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: context.matchText.caption.copyWith(
                              fontSize: 11.5,
                              height: 1.45,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(12, 0, 4, 2),
              child: Row(
                children: [
                  GameCardSeatsPill(
                    label: describeGameSeats(findGameSeats(gameType), l10n),
                  ),
                  const Spacer(),
                  GameCardHowToPlayButton(
                    label: l10n.playCardHowToPlayLabel(guide.name),
                    onPressed: onShowHowToPlay,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The logo on its own line (shrunk to fit, never cut) and the game's name under it.
class GameCardTitle extends StatelessWidget {
  const GameCardTitle({required this.gameType, required this.name, super.key});

  final GameType gameType;
  final String name;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SizedBox(
        height: 34,
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: GameWordmark(gameType: gameType, scale: 0.46),
        ),
      ),
      Text(
        name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: context.matchText.label.copyWith(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: NightMatchColors.ink,
        ),
      ),
    ],
  );
}
