import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/pill.dart';
import 'package:the_game/core/design/components/player_avatar.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/home/domain/models/hub_motm_models.dart';
import 'package:the_game/features/home/presentation/widgets/details/details_card.dart';
import 'package:the_game/features/home/presentation/widgets/details/details_formatters.dart';
import 'package:the_game/features/home/presentation/widgets/matches_formatters.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// "Man of the Match race" while the match is played: the top three by rating so far.
class MotmRaceCard extends StatelessWidget {
  const MotmRaceCard({required this.leaders, this.myPickId, super.key});

  final List<HubMotmPlayer> leaders;
  final String? myPickId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return DetailsCard(
      title: l10n.matchDetailsMotmRaceTitle,
      caption: l10n.matchDetailsMotmRaceCaption,
      child: Column(
        children: [
          for (final (index, player) in leaders.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: MatchSpacing.small),
              child: Row(
                children: [
                  SizedBox(
                    width: 22,
                    child: Text(
                      '${index + 1}',
                      style: context.matchText.digits.copyWith(
                        fontSize: 16,
                        color: NightMatchColors.muted,
                      ),
                    ),
                  ),
                  PlayerAvatar(initials: extractDisplayInitials(player.name)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      player.name,
                      style: context.matchText.label.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (player.playerId == myPickId) ...[
                    Pill(
                      label: l10n.matchDetailsMotmYourChoiceTag,
                      color: NightMatchColors.accent,
                      compact: true,
                    ),
                    const SizedBox(width: MatchSpacing.small),
                  ],
                  Text(
                    formatRating(player.rating),
                    style: context.matchText.digits.copyWith(
                      fontSize: 20,
                      color: index == 0
                          ? NightMatchColors.right
                          : NightMatchColors.ink,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// "Man of the Match" after the final whistle, and whether your pick was right.
class MotmWinnerCard extends StatelessWidget {
  const MotmWinnerCard({
    required this.standing,
    this.myPickId,
    this.myPickName,
    super.key,
  });

  final HubMotmStanding standing;
  final String? myPickId;
  final String? myPickName;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (standing.status == HubMotmStatus.noResult || standing.winners.isEmpty) {
      return DetailsCard(
        title: l10n.matchDetailsMotmWinnerTitle,
        child: Text(
          l10n.matchDetailsMotmNoResult,
          style: context.matchText.caption,
        ),
      );
    }
    final winner = standing.winners.first;
    final isRight =
        myPickId != null &&
        standing.winners.any((player) => player.playerId == myPickId);
    final pickName = myPickName;
    return DetailsCard(
      title: l10n.matchDetailsMotmWinnerTitle,
      caption: l10n.matchDetailsMotmWinnerCaption,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              PlayerAvatar(
                initials: extractDisplayInitials(winner.name),
                size: 48,
              ),
              const SizedBox(width: MatchSpacing.medium),
              Expanded(
                child: Text(
                  standing.winners.map((player) => player.name).join(' · '),
                  style: context.matchText.title.copyWith(fontSize: 18),
                ),
              ),
              const SizedBox(width: MatchSpacing.small),
              Text(
                formatRating(winner.rating),
                style: context.matchText.digits.copyWith(
                  fontSize: 24,
                  color: NightMatchColors.right,
                ),
              ),
            ],
          ),
          if (pickName != null) ...[
            const Divider(
              height: MatchSpacing.large,
              color: NightMatchColors.faintLine,
            ),
            Text(
              '${l10n.matchDetailsMotmYourPick(pickName)} · ${isRight ? l10n.matchDetailsMotmPickRight : l10n.matchDetailsMotmPickWrong}',
              style: context.matchText.label.copyWith(
                fontWeight: FontWeight.w600,
                color: isRight
                    ? NightMatchColors.right
                    : NightMatchColors.muted,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
