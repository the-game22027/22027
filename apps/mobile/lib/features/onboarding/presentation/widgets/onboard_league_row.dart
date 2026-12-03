import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';

/// Period pill tab and ranking row inside the `OnboardLeague` preview card.
class OnboardPeriodTab extends StatelessWidget {
  const OnboardPeriodTab({
    required this.label,
    required this.isSelected,
    required this.onTap,
    super.key,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: isSelected,
    button: true,
    child: Material(
      color: isSelected ? NightMatchColors.accent : Colors.transparent,
      borderRadius: BorderRadius.circular(MatchRadius.pill),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(MatchRadius.pill),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 32),
          child: Padding(
            padding: const EdgeInsetsDirectional.symmetric(horizontal: 12),
            child: Center(
              child: Text(
                label,
                style: context.matchText.caption.copyWith(
                  fontWeight: FontWeight.w500,
                  color: isSelected
                      ? NightMatchColors.onAccent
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

class OnboardLeagueRow extends StatelessWidget {
  const OnboardLeagueRow({required this.rank, required this.entry, super.key});

  final int rank;
  final ({String name, String points, bool isMe}) entry;

  @override
  Widget build(BuildContext context) {
    final accentColor = entry.isMe
        ? NightMatchColors.accent
        : NightMatchColors.muted;
    final initial = entry.name.isEmpty ? '' : entry.name.substring(0, 1);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: entry.isMe
            ? NightMatchColors.raisedHigh
            : NightMatchColors.raised,
        borderRadius: BorderRadius.circular(MatchRadius.medium),
        border: Border.all(
          color: entry.isMe ? NightMatchColors.accent : Colors.transparent,
          width: 1.5,
        ),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: MatchSpacing.medium,
          vertical: 10,
        ),
        child: Row(
          children: [
            SizedBox(
              width: 22,
              child: Text(
                '$rank',
                textAlign: TextAlign.center,
                style: context.matchText.digits.copyWith(color: accentColor),
              ),
            ),
            const SizedBox(width: MatchSpacing.medium),
            Container(
              width: 32,
              height: 32,
              decoration: const BoxDecoration(
                color: NightMatchColors.raisedHigh,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Text(
                initial,
                style: context.matchText.label.copyWith(
                  fontSize: 13,
                  color: accentColor,
                ),
              ),
            ),
            const SizedBox(width: MatchSpacing.medium),
            Expanded(child: Text(entry.name, style: context.matchText.label)),
            Text(
              entry.points,
              style: context.matchText.digits.copyWith(
                color: entry.isMe
                    ? NightMatchColors.accent
                    : NightMatchColors.ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
