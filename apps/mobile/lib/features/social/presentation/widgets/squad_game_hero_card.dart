import 'package:flutter/material.dart';
import 'package:the_game/core/design/games/game_backdrop.dart';
import 'package:the_game/core/design/games/game_brand.dart';
import 'package:the_game/core/design/games/game_wordmark.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/features/social/presentation/widgets/squad_game_card_parts.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Full-width party game hero card (`SquadNext.dc.html`: UNDERCOVER, SUS, SOLO).
class SquadGameHeroCard extends StatelessWidget {
  const SquadGameHeroCard({
    required this.cardKey,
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

  final Key cardKey;
  final GameType gameType;
  final String name;
  final String hook;
  final int minPlayers;
  final int maxPlayers;
  final int playerCount;
  final VoidCallback onOpen;
  final VoidCallback onShowHowToPlay;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final fit = describeSquadGameFit(
      playerCount: playerCount,
      minPlayers: minPlayers,
      maxPlayers: maxPlayers,
      l10n: l10n,
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(MatchRadius.card),
      child: Container(
        key: cardKey,
        constraints: const BoxConstraints(minHeight: 168),
        decoration: BoxDecoration(
          color: NightMatchColors.card,
          borderRadius: BorderRadius.circular(MatchRadius.card),
          border: Border.all(color: fit.borderColor),
        ),
        child: Stack(
          children: [
            PositionedDirectional(
              top: 0,
              bottom: 0,
              end: 0,
              width: 210,
              child: IgnorePointer(
                child: Opacity(
                  opacity: 0.7,
                  child: GameBackdrop(gameType: gameType),
                ),
              ),
            ),
            Positioned.fill(
              child: Material(
                type: MaterialType.transparency,
                child: InkWell(onTap: onOpen),
              ),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 56, 14),
              child: IgnorePointer(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          height: 44,
                          child: Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: GameWordmark(
                              gameType: gameType,
                              scale: 0.62,
                            ),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(name, style: context.matchText.label),
                        const SizedBox(height: 4),
                        Text(
                          hook,
                          style: context.matchText.body.copyWith(
                            fontSize: 13,
                            height: 1.45,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        SquadGameSeatsPill(label: '$minPlayers–$maxPlayers'),
                        SquadGameFitChip(fit: fit),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            PositionedDirectional(
              top: 6,
              end: 6,
              child: SquadGameGuideButton(
                buttonKey: Key(
                  'squad-guide-${findGameBrand(gameType).wordmark}',
                ),
                semanticLabel: l10n.playCardHowToPlayLabel(name),
                onPressed: onShowHowToPlay,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
