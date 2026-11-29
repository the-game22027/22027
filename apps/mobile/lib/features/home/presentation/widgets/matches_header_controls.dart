import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/pill.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/home/presentation/widgets/matches_formatters.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Title (`الماتشات`) and player's total prediction points pill (`124 نقطة`).
class MatchesTopHeader extends StatelessWidget {
  const MatchesTopHeader({required this.totalPoints, super.key});

  final int totalPoints;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(
            l10n.matchesHeaderTitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.matchText.headline.copyWith(
              fontSize: 30,
              height: 1.2,
            ),
          ),
        ),
        const SizedBox(width: MatchSpacing.small),
        Pill(
          label: l10n.matchesPointsPill(totalPoints),
          color: NightMatchColors.amber,
          background: NightMatchColors.raised,
        ),
      ],
    );
  }
}

/// 5-day date selector centered around [todayUtc] (`Main.dc.html` & `NoMatches.dc.html`).
class MatchesDateStrip extends StatelessWidget {
  const MatchesDateStrip({
    required this.todayUtc,
    required this.selectedDayOffset,
    required this.onSelectDayOffset,
    super.key,
  });

  final DateTime todayUtc;
  final int selectedDayOffset;
  final ValueChanged<int> onSelectDayOffset;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    const offsets = [-2, -1, 0, 1, 2];
    return Row(
      children: [
        for (var index = 0; index < offsets.length; index++) ...[
          if (index > 0) const SizedBox(width: MatchSpacing.small),
          Expanded(
            child: _DateTile(
              date: todayUtc.add(Duration(days: offsets[index])),
              label: offsets[index] == 0
                  ? l10n.matchesDateToday
                  : formatMatchStripWeekday(
                      todayUtc.add(Duration(days: offsets[index])),
                      l10n,
                    ),
              isSelected: offsets[index] == selectedDayOffset,
              onTap: () => onSelectDayOffset(offsets[index]),
            ),
          ),
        ],
      ],
    );
  }
}

class _DateTile extends StatelessWidget {
  const _DateTile({
    required this.date,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final DateTime date;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(MatchRadius.medium),
      side: BorderSide(
        color: isSelected ? NightMatchColors.amber : NightMatchColors.line,
        width: isSelected ? 1.5 : 1,
      ),
    );
    return Semantics(
      selected: isSelected,
      button: true,
      child: Material(
        color: isSelected
            ? NightMatchColors.raisedHigh
            : NightMatchColors.raised,
        shape: shape,
        child: InkWell(
          onTap: onTap,
          customBorder: shape,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 64),
            child: Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: MatchSpacing.tiny,
                vertical: 6,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.matchText.caption.copyWith(
                      color: isSelected
                          ? NightMatchColors.ink
                          : NightMatchColors.muted,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${date.day}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textDirection: TextDirection.ltr,
                    style: context.matchText.digits.copyWith(
                      fontSize: 20,
                      color: isSelected
                          ? NightMatchColors.amber
                          : NightMatchColors.ink,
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
