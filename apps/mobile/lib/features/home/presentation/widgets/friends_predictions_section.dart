import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/components/pill.dart';
import 'package:the_game/core/design/components/player_avatar.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/home/domain/models/hub_detail_models.dart';
import 'package:the_game/features/home/domain/models/hub_match_models.dart';
import 'package:the_game/features/home/presentation/widgets/details/details_card.dart';
import 'package:the_game/features/home/presentation/widgets/matches_formatters.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Friends' predictions after kickoff (DEC-21), in the same section card as the rest of the screen.
class FriendsPredictionsSection extends StatelessWidget {
  const FriendsPredictionsSection({
    required this.match,
    required this.friends,
    super.key,
  });

  final HubMatch match;
  final List<HubFriendPick> friends;

  @override
  Widget build(BuildContext context) => DetailsCard(
    title: AppLocalizations.of(context).matchDetailsFriendsTitle,
    child: Column(
      children: [
        for (final friend in friends)
          _FriendPickRow(match: match, friend: friend),
      ],
    ),
  );
}

class _FriendPickRow extends StatelessWidget {
  const _FriendPickRow({required this.match, required this.friend});

  final HubMatch match;
  final HubFriendPick friend;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final hasScore = friend.homeGoals != null && friend.awayGoals != null;
    final pickLabel = hasScore
        ? formatNamedScorePick(
            homeName: match.homeTeam.name,
            awayName: match.awayTeam.name,
            homeGoals: friend.homeGoals!,
            awayGoals: friend.awayGoals!,
            l10n: l10n,
          )
        : '—';
    final points = friend.points;
    final hasPositivePoints = points != null && points > 0;
    final pointsLabel = switch (points) {
      null => null,
      > 0 when friend.isExactHit => l10n.predictionsFriendExactPoints(points),
      > 0 => l10n.predictionsFriendPoints(points),
      _ => '0',
    };
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(vertical: 10),
      child: Row(
        children: [
          PlayerAvatar(
            initials: extractDisplayInitials(friend.user.displayName),
            avatarUrl: friend.user.avatarUrl,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  friend.user.displayName,
                  style: context.matchText.label.copyWith(fontSize: 15),
                ),
                Text(pickLabel, style: context.matchText.caption),
              ],
            ),
          ),
          if (pointsLabel != null) ...[
            const SizedBox(width: MatchSpacing.small),
            Pill(
              label: pointsLabel,
              color: hasPositivePoints
                  ? NightMatchColors.right
                  : NightMatchColors.muted,
            ),
          ],
        ],
      ),
    );
  }
}
