import 'package:flutter/material.dart';

import 'package:the_game/core/design/icons/app_icon.dart';
import 'package:the_game/core/design/icons/app_icons.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/leaderboards/domain/models/leaderboard_codes.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The name of a period as the player reads it.
String describeLeaderboardKind(LeaderboardKind kind, AppLocalizations l10n) =>
    switch (kind) {
      LeaderboardKind.weekly => l10n.rankingPeriodWeek,
      LeaderboardKind.monthly => l10n.rankingPeriodMonth,
      LeaderboardKind.seasonal => l10n.rankingPeriodSeason,
      LeaderboardKind.allTime => l10n.rankingPeriodAllTime,
    };

/// Picks the period of the board: one tap chooses and closes, the chosen one has a check.
Future<void> showLeaderboardPeriodSheet(
  BuildContext context, {
  required LeaderboardKind selected,
  required ValueChanged<LeaderboardKind> onSelected,
}) => showModalBottomSheet<void>(
  context: context,
  backgroundColor: NightMatchColors.card,
  shape: const RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
  ),
  builder: (sheetContext) {
    final l10n = AppLocalizations.of(sheetContext);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          MatchSpacing.extraLarge,
          14,
          MatchSpacing.extraLarge,
          MatchSpacing.large,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: NightMatchColors.line,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              l10n.rankingPeriodSheetTitle,
              style: sheetContext.matchText.headline.copyWith(fontSize: 26),
            ),
            const SizedBox(height: MatchSpacing.small),
            for (final kind in LeaderboardKind.values)
              _PeriodRow(
                label: describeLeaderboardKind(kind, l10n),
                isSelected: kind == selected,
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  onSelected(kind);
                },
              ),
          ],
        ),
      ),
    );
  },
);

class _PeriodRow extends StatelessWidget {
  const _PeriodRow({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: isSelected,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(MatchRadius.medium),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 52),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: context.matchText.body.copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: isSelected
                      ? NightMatchColors.amber
                      : NightMatchColors.ink,
                ),
              ),
            ),
            if (isSelected)
              const AppIcon(
                AppIcons.check,
                size: 20,
                color: NightMatchColors.amber,
              ),
          ],
        ),
      ),
    ),
  );
}
