import 'package:flutter/material.dart';
import 'package:the_game/core/design/components/pressable_surface.dart';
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

/// The period of the board as a light control that drops a small menu under itself (PO,
/// 2026-12-01): the four periods, the chosen one accent with a check. One tap chooses and closes.
class LeaderboardPeriodMenu extends StatelessWidget {
  const LeaderboardPeriodMenu({
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final LeaderboardKind selected;
  final ValueChanged<LeaderboardKind> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return MenuAnchor(
      alignmentOffset: const Offset(0, 4),
      style: MenuStyle(
        backgroundColor: const WidgetStatePropertyAll(NightMatchColors.card),
        surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
        elevation: const WidgetStatePropertyAll(8),
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(vertical: 6),
        ),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(MatchRadius.medium),
            side: const BorderSide(color: NightMatchColors.line),
          ),
        ),
      ),
      menuChildren: [
        for (final kind in LeaderboardKind.values)
          MenuItemButton(
            onPressed: () => onSelected(kind),
            style: const ButtonStyle(
              minimumSize: WidgetStatePropertyAll(Size(168, 46)),
              padding: WidgetStatePropertyAll(
                EdgeInsetsDirectional.symmetric(horizontal: 16),
              ),
            ),
            trailingIcon: kind == selected
                ? const AppIcon(
                    AppIcons.check,
                    size: 18,
                    color: NightMatchColors.accent,
                  )
                : null,
            child: Text(
              describeLeaderboardKind(kind, l10n),
              style: context.matchText.label.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: kind == selected
                    ? NightMatchColors.accent
                    : NightMatchColors.ink,
              ),
            ),
          ),
      ],
      builder: (context, controller, _) => Semantics(
        button: true,
        label: l10n.rankingPeriodSheetTitle,
        child: PressableSurface(
          borderRadius: BorderRadius.circular(MatchRadius.small),
          onTap: () =>
              controller.isOpen ? controller.close() : controller.open(),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: MatchSizes.touchTarget,
            ),
            child: Padding(
              padding: const EdgeInsetsDirectional.symmetric(horizontal: 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const AppIcon(
                    AppIcons.calendar,
                    size: 16,
                    color: NightMatchColors.accent,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    describeLeaderboardKind(selected, l10n),
                    style: context.matchText.label.copyWith(
                      fontSize: 13,
                      color: NightMatchColors.accent,
                    ),
                  ),
                  const SizedBox(width: 4),
                  AnimatedRotation(
                    turns: controller.isOpen ? 0.5 : 0,
                    duration: const Duration(milliseconds: 180),
                    child: const AppIcon(
                      AppIcons.chevronDown,
                      size: 14,
                      color: NightMatchColors.accent,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
