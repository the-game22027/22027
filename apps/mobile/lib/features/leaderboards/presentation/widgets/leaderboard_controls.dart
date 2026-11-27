import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/segmented_tabs.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/leaderboards/domain/models/leaderboard_codes.dart';
import 'package:the_game/features/leaderboards/presentation/view_models/leaderboard_selection.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Category tabs, period chips, and monthly prize strip on `LeaderboardScreen`.
class LeaderboardControls extends StatelessWidget {
  const LeaderboardControls({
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
    final periods = [
      (LeaderboardKind.weekly, l10n.rankingPeriodWeek),
      (LeaderboardKind.monthly, l10n.rankingPeriodMonth),
      (LeaderboardKind.seasonal, l10n.rankingPeriodSeason),
      (LeaderboardKind.allTime, l10n.rankingPeriodAllTime),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SegmentedTabs<LeaderboardCategory>(
          options: [
            (LeaderboardCategory.predictions, l10n.rankingBoardPredictions),
            (LeaderboardCategory.battles, l10n.rankingBoardBattles),
          ],
          selected: selection.category,
          onSelected: onCategorySelected,
        ),
        const SizedBox(height: 14),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (var index = 0; index < periods.length; index++) ...[
                if (index > 0) const SizedBox(width: MatchSpacing.tiny),
                _PeriodOutlineChip(
                  label: periods[index].$2,
                  isSelected: periods[index].$1 == selection.kind,
                  onTap: () => onKindSelected(periods[index].$1),
                ),
              ],
            ],
          ),
        ),
        if (selection.kind == LeaderboardKind.monthly) ...[
          const SizedBox(height: 14),
          DecoratedBox(
            decoration: BoxDecoration(
              color: NightMatchColors.amber.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(MatchRadius.medium),
              border: Border.all(
                color: NightMatchColors.amber.withValues(alpha: 0.40),
              ),
            ),
            child: Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: MatchSpacing.medium,
                vertical: 10,
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.emoji_events_outlined,
                    size: 20,
                    color: NightMatchColors.amber,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      l10n.rankingMonthlyPrizeBanner,
                      style: context.matchText.body.copyWith(
                        fontSize: 13,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _PeriodOutlineChip extends StatelessWidget {
  const _PeriodOutlineChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: isSelected,
    button: true,
    child: Material(
      color: Colors.transparent,
      shape: StadiumBorder(
        side: BorderSide(
          color: isSelected ? NightMatchColors.amber : NightMatchColors.line,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 36),
          child: Padding(
            padding: const EdgeInsetsDirectional.symmetric(horizontal: 10),
            child: Center(
              child: Text(
                label,
                style: context.matchText.label.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: isSelected
                      ? NightMatchColors.amber
                      : NightMatchColors.muted,
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
