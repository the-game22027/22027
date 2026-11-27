import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart' hide TextDirection;

import 'package:the_game/core/design/components/player_avatar.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/leaderboards/domain/models/leaderboard_row.dart';
import 'package:the_game/features/leaderboards/presentation/view_models/leaderboard_board_state.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

final _westernDigitsFormat = NumberFormat.decimalPattern('en_US');

String formatLeaderboardPoints(int points) =>
    _westernDigitsFormat.format(points);

/// One ranked player row on `LeaderboardScreen` (`Leaderboard.dc.html`).
class LeaderboardEntryTile extends StatelessWidget {
  const LeaderboardEntryTile({required this.row, super.key});

  final LeaderboardRow row;

  @override
  Widget build(BuildContext context) {
    final trimmed = row.user.displayName.trim();
    final initial = trimmed.isEmpty ? '?' : trimmed.substring(0, 1);
    final isTopThree = row.rank <= 3;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: row.isMe ? NightMatchColors.raisedHigh : NightMatchColors.card,
        borderRadius: BorderRadius.circular(MatchRadius.medium),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: MatchSpacing.medium,
          vertical: 9,
        ),
        child: Row(
          children: [
            SizedBox(
              width: 26,
              child: Text(
                '${row.rank}',
                textAlign: TextAlign.center,
                style: context.matchText.digits.copyWith(
                  fontSize: 17,
                  color: isTopThree
                      ? NightMatchColors.amber
                      : NightMatchColors.muted,
                ),
              ),
            ),
            const SizedBox(width: MatchSpacing.medium),
            PlayerAvatar(initials: initial, size: 32, isMe: row.isMe),
            const SizedBox(width: MatchSpacing.medium),
            Expanded(
              child: Text(
                row.user.displayName,
                style: context.matchText.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: MatchSpacing.small),
            Text(
              formatLeaderboardPoints(row.points),
              textDirection: TextDirection.ltr,
              style: context.matchText.digits.copyWith(fontSize: 17),
            ),
          ],
        ),
      ),
    );
  }
}

/// Floating bar pinned above the bottom navigation bar showing the signed-in player's rank.
class MyRankBar extends StatelessWidget {
  const MyRankBar({required this.board, super.key});

  final LeaderboardBoardState board;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final rank = board.myRank.rank;
    final gap = board.gapToHigherRank;
    final subtitle = switch ((rank, gap)) {
      (null, _) => l10n.rankingNoPointsYet,
      (1, _) => l10n.rankingYouLead,
      (_, final higher?) => l10n.rankingPointsToPass(
        higher.pointsGap,
        higher.rank,
      ),
      _ => null,
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        color: NightMatchColors.raisedHigh,
        borderRadius: BorderRadius.circular(MatchSpacing.large),
        border: Border.all(color: NightMatchColors.amber, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: NightMatchColors.studioNight.withValues(alpha: 0.75),
            offset: const Offset(0, -8),
            blurRadius: 24,
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.all(MatchSpacing.medium),
        child: Row(
          children: [
            SizedBox(
              width: 38,
              child: Text(
                rank == null ? '—' : '#$rank',
                textAlign: TextAlign.center,
                textDirection: TextDirection.ltr,
                style: context.matchText.digits.copyWith(
                  color: NightMatchColors.amber,
                ),
              ),
            ),
            const SizedBox(width: MatchSpacing.medium),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.rankingYouLabel, style: context.matchText.label),
                  if (subtitle != null)
                    Text(subtitle, style: context.matchText.caption),
                ],
              ),
            ),
            Text(
              formatLeaderboardPoints(board.myRank.points),
              textDirection: TextDirection.ltr,
              style: context.matchText.digits.copyWith(
                color: NightMatchColors.amber,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
