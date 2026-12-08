import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/avatar_photo.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/games/who_holds/domain/models/who_holds_end_summary.dart';
import 'package:the_game/features/battles/games/who_holds/presentation/widgets/meen_seats.dart';
import 'package:the_game/features/battles/games/who_holds/presentation/widgets/meen_star_dialog.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// One ranked row on `MeenEnd` (`MeenEnd.dc.html`): place, initials, stats, stars, and count.
class MeenStandingRow extends StatelessWidget {
  const MeenStandingRow({
    required this.place,
    required this.name,
    required this.stars,
    required this.stats,
    required this.isMe,
    this.avatarUrl,
    super.key,
  });

  final int place;
  final String name;
  final String? avatarUrl;
  final int stars;
  final WhoHoldsPlayerSummary? stats;
  final bool isMe;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final seatColor = isMe ? NightMatchColors.accent : NightMatchColors.rival;
    return Container(
      constraints: const BoxConstraints(minHeight: 58),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: NightMatchColors.card,
        borderRadius: BorderRadius.circular(MatchRadius.medium),
        border: Border.all(
          color: isMe
              ? NightMatchColors.yellowCard.withValues(alpha: 0.55)
              : NightMatchColors.faintLine,
          width: 1.5,
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 24,
            child: Text(
              '$place',
              style: context.matchText.digits.copyWith(
                fontSize: 20,
                color: place == 1
                    ? NightMatchColors.yellowCard
                    : NightMatchColors.muted,
              ),
            ),
          ),
          const SizedBox(width: MatchSpacing.small),
          Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: NightMatchColors.raisedHigh,
              border: Border.all(color: seatColor, width: 1.5),
            ),
            child: AvatarPhoto(
              url: avatarUrl,
              size: 31,
              fallback: Text(
                meenInitials(name),
                style: context.matchText.label.copyWith(
                  fontSize: 11,
                  color: seatColor,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: context.matchText.label),
                if (stats != null)
                  Text(
                    l10n.whoHoldsEndRowStats(stats!.named, stats!.survived),
                    style: context.matchText.caption.copyWith(fontSize: 11.5),
                  ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const MeenStarMark(size: 16),
                  const SizedBox(width: 4),
                  Text(
                    '$stars',
                    style: context.matchText.digits.copyWith(
                      fontSize: 20,
                      color: NightMatchColors.yellowCard,
                    ),
                  ),
                ],
              ),
              if (stats != null)
                Text(
                  l10n.whoHoldsEndRowPoints(stats!.points),
                  style: context.matchText.caption.copyWith(fontSize: 11),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Fastest catch highlight card on `MeenEnd`.
class MeenFastestCatchCard extends StatelessWidget {
  const MeenFastestCatchCard({
    required this.battle,
    required this.catchInfo,
    super.key,
  });

  final BattleState battle;
  final WhoHoldsFastestCatch catchInfo;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final guesser = meenParticipantName(
      battle,
      catchInfo.guesserId,
      l10n.battleYou,
    );
    final owner = meenParticipantName(
      battle,
      catchInfo.participantId,
      l10n.battleYou,
    );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: NightMatchColors.card,
        borderRadius: BorderRadius.circular(MatchSpacing.large),
        border: Border.all(
          color: NightMatchColors.right.withValues(alpha: 0.45),
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.whoHoldsEndFastestTitle,
            style: context.matchText.label.copyWith(
              fontSize: 12,
              color: NightMatchColors.right,
            ),
          ),
          const SizedBox(height: MatchSpacing.tiny),
          Text(
            l10n.whoHoldsEndFastestLine(
              guesser,
              owner,
              catchInfo.entityName,
              catchInfo.openTiles,
            ),
            style: context.matchText.body.copyWith(fontSize: 13, height: 1.5),
          ),
        ],
      ),
    );
  }
}
