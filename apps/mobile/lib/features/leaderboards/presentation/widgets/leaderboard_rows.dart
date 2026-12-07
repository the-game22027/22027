import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/glass_edge.dart';
import 'package:the_game/core/design/components/player_avatar.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/leaderboards/domain/models/leaderboard_row.dart';
import 'package:the_game/features/leaderboards/presentation/widgets/leaderboard_formats.dart';

/// The board after the podium, the fourth place on, in one card with a hairline between players.
/// The signed-in player's row is tinted and accent.
class LeaderboardList extends StatelessWidget {
  const LeaderboardList({required this.rows, super.key});

  final List<LeaderboardRow> rows;

  @override
  Widget build(BuildContext context) => GlassEdge(
    borderRadius: BorderRadius.circular(MatchRadius.large),
    child: Column(
      children: [
        for (var index = 0; index < rows.length; index++) ...[
          if (index > 0)
            const Divider(
              height: 1,
              thickness: 1,
              color: NightMatchColors.faintLine,
            ),
          _Row(row: rows[index]),
        ],
      ],
    ),
  );
}

class _Row extends StatelessWidget {
  const _Row({required this.row});

  final LeaderboardRow row;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: row.isMe
        ? NightMatchColors.accent.withValues(alpha: 0.09)
        : Colors.transparent,
    child: Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: MatchSpacing.medium,
        vertical: 10,
      ),
      child: Row(
        children: [
          SizedBox(
            width: 28,
            child: Text(
              '${row.rank}',
              textAlign: TextAlign.center,
              style: context.matchText.digits.copyWith(
                fontSize: 16,
                color: NightMatchColors.muted,
              ),
            ),
          ),
          const SizedBox(width: MatchSpacing.medium),
          PlayerAvatar(
            initials: findLeaderboardInitial(row.user.displayName),
            avatarUrl: row.user.avatarUrl,
            size: 34,
            isMe: row.isMe,
          ),
          const SizedBox(width: MatchSpacing.medium),
          Expanded(
            child: Text(
              row.user.displayName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.matchText.label.copyWith(
                color: row.isMe
                    ? NightMatchColors.accent
                    : NightMatchColors.ink,
              ),
            ),
          ),
          const SizedBox(width: MatchSpacing.small),
          Text(
            formatLeaderboardPoints(row.points),
            textDirection: TextDirection.ltr,
            style: context.matchText.digits.copyWith(
              fontSize: 16,
              color: row.isMe ? NightMatchColors.accent : NightMatchColors.ink,
            ),
          ),
        ],
      ),
    ),
  );
}
