import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/glass_edge.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/leaderboards/presentation/view_models/leaderboard_board_state.dart';
import 'package:the_game/features/leaderboards/presentation/widgets/leaderboard_formats.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The signed-in player's standing, a card that sits right on the nav bar: where they are, what
/// gets them one place higher, and their points. Accent-lit like the bar's chosen tab.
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
    return GlassEdge(
      borderRadius: BorderRadius.circular(MatchRadius.large),
      color: Color.alphaBlend(
        NightMatchColors.accent.withValues(alpha: 0.10),
        NightMatchColors.card,
      ),
      edgeColor: NightMatchColors.accent,
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: MatchSpacing.medium,
          vertical: 10,
        ),
        child: Row(
          children: [
            SizedBox(
              width: 44,
              child: Text(
                rank == null ? '—' : '#$rank',
                textAlign: TextAlign.center,
                textDirection: TextDirection.ltr,
                style: context.matchText.digits.copyWith(
                  fontSize: 20,
                  color: NightMatchColors.accent,
                ),
              ),
            ),
            const SizedBox(width: MatchSpacing.small),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.rankingYouLabel, style: context.matchText.label),
                  if (subtitle != null)
                    Text(
                      subtitle,
                      style: context.matchText.caption.copyWith(
                        color: NightMatchColors.muted,
                      ),
                    ),
                ],
              ),
            ),
            Text(
              formatLeaderboardPoints(board.myRank.points),
              textDirection: TextDirection.ltr,
              style: context.matchText.digits.copyWith(
                fontSize: 20,
                color: NightMatchColors.accent,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
