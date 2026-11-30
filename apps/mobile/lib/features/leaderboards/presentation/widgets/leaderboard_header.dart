import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/sliding_segments.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/features/leaderboards/domain/models/leaderboard_codes.dart';
import 'package:the_game/features/leaderboards/presentation/view_models/leaderboard_selection.dart';
import 'package:the_game/features/leaderboards/presentation/widgets/leaderboard_period_menu.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The top of the ranking tab: the title with the period as a dropdown at its end, then the
/// predictions / questions switch.
class LeaderboardHeader extends StatelessWidget {
  const LeaderboardHeader({
    required this.selection,
    required this.onCategorySelected,
    required this.onKindSelected,
    super.key,
  });

  final LeaderboardSelection selection;
  final ValueChanged<LeaderboardCategory> onCategorySelected;
  final ValueChanged<LeaderboardKind> onKindSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                l10n.rankingTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.matchText.pageTitle,
              ),
            ),
            const SizedBox(width: MatchSpacing.small),
            LeaderboardPeriodMenu(
              selected: selection.kind,
              onSelected: onKindSelected,
            ),
          ],
        ),
        const SizedBox(height: MatchSpacing.large),
        SlidingSegments<LeaderboardCategory>(
          options: [
            (LeaderboardCategory.predictions, l10n.rankingBoardPredictions),
            (LeaderboardCategory.battles, l10n.rankingBoardBattles),
          ],
          selected: selection.category,
          onSelected: onCategorySelected,
        ),
      ],
    );
  }
}
