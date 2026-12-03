import 'package:flutter/material.dart';
import 'package:the_game/core/design/components/glass_edge.dart';
import 'package:the_game/core/design/components/pressable_surface.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/home/presentation/view_models/matches_week_overview.dart';
import 'package:the_game/features/home/presentation/widgets/matches_formatters.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The week as seven small tiles around today (`MainNextB`): a dot under a day with matches,
/// red when one is live. The chosen day has no fill: its name and number turn accent over a short
/// accent line (PO, 2026-11-30). A tile is 44 points wide, the touch target.
class MatchesWeekBar extends StatelessWidget {
  const MatchesWeekBar({
    required this.todayUtc,
    required this.selectedDayOffset,
    required this.overview,
    required this.onSelectDayOffset,
    super.key,
  });

  final DateTime todayUtc;
  final int selectedDayOffset;
  final MatchesWeekOverview overview;
  final ValueChanged<int> onSelectDayOffset;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      container: true,
      label: l10n.matchesWeekBarLabel,
      child: GlassEdge(
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: 6,
            vertical: 8,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (final offset in weekBarDayOffsets)
                _DayTile(
                  label: offset == 0
                      ? l10n.matchesDateToday
                      : formatMatchStripWeekday(
                          todayUtc.add(Duration(days: offset)),
                          l10n,
                        ),
                  dayOfMonth: todayUtc.add(Duration(days: offset)).day,
                  dot: overview.days[offset],
                  isSelected: offset == selectedDayOffset,
                  onTap: () => onSelectDayOffset(offset),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DayTile extends StatelessWidget {
  const _DayTile({
    required this.label,
    required this.dayOfMonth,
    required this.dot,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final int dayOfMonth;
  final MatchesDayDot? dot;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final dotColor = switch (dot) {
      MatchesDayDot(hasLiveMatch: true) => NightMatchColors.wrong,
      MatchesDayDot(matchCount: > 0) => NightMatchColors.muted,
      _ => Colors.transparent,
    };
    return Semantics(
      selected: isSelected,
      button: true,
      child: PressableSurface(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: SizedBox(
          width: 44,
          height: 58,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.matchText.caption.copyWith(
                  fontSize: 10.5,
                  color: isSelected
                      ? NightMatchColors.accent
                      : NightMatchColors.muted,
                ),
              ),
              Text(
                '$dayOfMonth',
                textDirection: TextDirection.ltr,
                style: context.matchText.digits.copyWith(
                  fontSize: 18,
                  height: 1.1,
                  color: isSelected
                      ? NightMatchColors.accent
                      : NightMatchColors.ink,
                ),
              ),
              const SizedBox(height: 3),
              // The chosen day's line takes the place of its dot.
              DecoratedBox(
                decoration: BoxDecoration(
                  color: isSelected ? NightMatchColors.accent : dotColor,
                  borderRadius: BorderRadius.circular(2),
                ),
                child: SizedBox(
                  width: isSelected ? 16 : 5,
                  height: isSelected ? 3 : 5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
