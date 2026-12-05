import 'package:flutter/material.dart';
import 'package:the_game/core/design/icons/world_art.dart';
import 'package:the_game/core/design/icons/world_arts.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/social/presentation/widgets/squad_game_card_parts.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Full-width party game hero card (`SquadNext.dc.html`: UNDERCOVER, SUS, SOLO).
class SquadGameHeroCard extends StatelessWidget {
  const SquadGameHeroCard({
    required this.cardKey,
    required this.wordmark,
    required this.subtitle,
    required this.hook,
    required this.worldArt,
    required this.minPlayers,
    required this.maxPlayers,
    required this.playerCount,
    required this.onOpen,
    required this.onShowHowToPlay,
    this.wordmarkSize = 28,
    super.key,
  });

  final Key cardKey;
  final String wordmark;
  final String subtitle;
  final String hook;
  final WorldArts worldArt;
  final int minPlayers;
  final int maxPlayers;
  final int playerCount;
  final VoidCallback onOpen;
  final VoidCallback onShowHowToPlay;
  final double wordmarkSize;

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
            Positioned.fill(
              child: ExcludeSemantics(
                child: Opacity(
                  opacity: 0.72,
                  child: LayoutBuilder(
                    builder: (context, box) => OverflowBox(
                      alignment: Alignment.topCenter,
                      minHeight: 0,
                      maxHeight: double.infinity,
                      child: Transform.translate(
                        offset: const Offset(0, -140),
                        child: SizedBox(
                          width: box.maxWidth,
                          height: box.maxWidth * 844 / 390,
                          child: WorldArt(worldArt),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: AlignmentDirectional.centerStart,
                      end: AlignmentDirectional.centerEnd,
                      colors: [
                        NightMatchColors.card,
                        NightMatchColors.card.withValues(alpha: 0.62),
                        NightMatchColors.card.withValues(alpha: 0.14),
                      ],
                      stops: const [0.36, 0.72, 1.0],
                    ),
                  ),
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
                        Directionality(
                          textDirection: TextDirection.ltr,
                          child: Text(
                            wordmark,
                            style: context.matchText.digits.copyWith(
                              fontSize: wordmarkSize,
                              height: 1.05,
                              letterSpacing: 1.2,
                              shadows: [
                                Shadow(
                                  blurRadius: 14,
                                  color: NightMatchColors.pitchNight.withValues(
                                    alpha: 0.75,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(subtitle, style: context.matchText.caption),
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
                buttonKey: Key('squad-guide-$wordmark'),
                semanticLabel: l10n.playCardHowToPlayLabel(subtitle),
                onPressed: onShowHowToPlay,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
