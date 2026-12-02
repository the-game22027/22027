import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/server_clock_ticker.dart';
import 'package:the_game/features/battles/games/high_press/domain/models/press_card.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Translates a `PressCardGroup` into its short badge (`PressPlay.dc.html`).
String translatePressGroup(PressCardGroup group, AppLocalizations l10n) =>
    switch (group) {
      PressCardGroup.club => l10n.highPressGroupClub,
      PressCardGroup.league => l10n.highPressGroupLeague,
      PressCardGroup.honour => l10n.highPressGroupHonour,
      PressCardGroup.origin => l10n.highPressGroupOrigin,
      PressCardGroup.position => l10n.highPressGroupPosition,
      PressCardGroup.era => l10n.highPressGroupEra,
      PressCardGroup.unknown => '•',
    };

/// Top pot ladder and phase strip (`PressPlay.dc.html` `section aria-label="الجايزة"`).
class HighPressPotBar extends StatelessWidget {
  const HighPressPotBar({
    required this.phaseLabel,
    required this.phaseBg,
    required this.phaseFg,
    required this.pots,
    required this.depth,
    this.deadline,
    super.key,
  });

  final String phaseLabel;
  final Color phaseBg;
  final Color phaseFg;
  final List<int> pots;
  final int depth;
  final DateTime? deadline;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsetsDirectional.symmetric(
      horizontal: MatchSpacing.medium,
      vertical: MatchSpacing.small,
    ),
    decoration: BoxDecoration(
      color: NightMatchColors.card,
      borderRadius: BorderRadius.circular(MatchSpacing.large),
      border: Border.all(color: NightMatchColors.line),
    ),
    child: Row(
      children: [
        Container(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: 10,
            vertical: MatchSpacing.tiny,
          ),
          decoration: BoxDecoration(
            color: phaseBg,
            borderRadius: BorderRadius.circular(MatchRadius.pill),
          ),
          child: Text(
            phaseLabel,
            style: context.matchText.caption.copyWith(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: phaseFg,
            ),
          ),
        ),
        const SizedBox(width: MatchSpacing.small),
        Expanded(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < pots.length; i++) ...[
                if (i > 0) const SizedBox(width: 4),
                _PotStepChip(
                  value: pots[i],
                  isActive: i == depth - 1,
                  isPassed: i < depth - 1,
                ),
              ],
            ],
          ),
        ),
        const SizedBox(width: MatchSpacing.small),
        ServerClockTicker(
          builder: (context, serverNow) {
            final seconds = deadline == null
                ? 0
                : countSecondsLeft(deadline!, serverNow);
            final isUrgent = deadline != null && seconds <= 4;
            return Text(
              formatClock(seconds),
              style: context.matchText.digits.copyWith(
                fontSize: 20,
                color: isUrgent ? NightMatchColors.wrong : NightMatchColors.ink,
              ),
            );
          },
        ),
      ],
    ),
  );
}

class _PotStepChip extends StatelessWidget {
  const _PotStepChip({
    required this.value,
    required this.isActive,
    required this.isPassed,
  });

  final int value;
  final bool isActive;
  final bool isPassed;

  @override
  Widget build(BuildContext context) {
    final bg = isActive
        ? NightMatchColors.accent
        : isPassed
        ? NightMatchColors.raisedHigh
        : NightMatchColors.card.withValues(alpha: 0);
    final fg = isActive
        ? NightMatchColors.onAccent
        : isPassed
        ? NightMatchColors.muted
        : NightMatchColors.ink.withValues(alpha: 0.55);
    return Container(
      constraints: const BoxConstraints(minWidth: 30, minHeight: 28),
      padding: const EdgeInsetsDirectional.symmetric(horizontal: 4),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(MatchSpacing.small),
        border: Border.all(
          color: isActive
              ? NightMatchColors.accent
              : NightMatchColors.faintLine,
        ),
      ),
      child: Text(
        '$value',
        style: context.matchText.digits.copyWith(fontSize: 13.5, color: fg),
      ),
    );
  }
}
