import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/sliding_segments.dart';
import 'package:the_game/core/design/icons/app_icon.dart';
import 'package:the_game/core/design/icons/app_icons.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/leaderboards/domain/models/leaderboard_codes.dart';
import 'package:the_game/features/leaderboards/presentation/view_models/leaderboard_selection.dart';
import 'package:the_game/features/leaderboards/presentation/widgets/leaderboard_period_sheet.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The top of the ranking tab: the title with the period as a light control at its end (it opens
/// a sheet, like the league filter of the matches tab), then the predictions / questions switch.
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
            _PeriodControl(
              label: describeLeaderboardKind(selection.kind, l10n),
              onPressed: () => showLeaderboardPeriodSheet(
                context,
                selected: selection.kind,
                onSelected: onKindSelected,
              ),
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

class _PeriodControl extends StatelessWidget {
  const _PeriodControl({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: AppLocalizations.of(context).rankingPeriodSheetTitle,
    child: InkWell(
      borderRadius: BorderRadius.circular(MatchRadius.small),
      onTap: onPressed,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: MatchSizes.touchTarget),
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(horizontal: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const AppIcon(
                AppIcons.calendar,
                size: 16,
                color: NightMatchColors.amber,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: context.matchText.label.copyWith(
                  fontSize: 13,
                  color: NightMatchColors.amber,
                ),
              ),
              const SizedBox(width: 4),
              const AppIcon(
                AppIcons.chevronDown,
                size: 14,
                color: NightMatchColors.amber,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
