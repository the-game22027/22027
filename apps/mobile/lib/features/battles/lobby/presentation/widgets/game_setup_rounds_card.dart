import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/glass_edge.dart';
import 'package:the_game/core/design/icons/app_icon.dart';
import 'package:the_game/core/design/icons/app_icons.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// "How many rounds?" with a round stepper on a solid card (artboard `GameSetup`).
class GameSetupRoundsCard extends StatelessWidget {
  const GameSetupRoundsCard({
    required this.rounds,
    required this.officialRounds,
    required this.maxRounds,
    required this.onChange,
    super.key,
  });

  final int rounds;
  final int officialRounds;
  final int maxRounds;
  final ValueChanged<int> onChange;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return GlassEdge(
      borderRadius: BorderRadius.circular(MatchRadius.large),
      child: Padding(
        padding: const EdgeInsets.all(MatchSpacing.medium + 2),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.gameSetupRoundsTitle,
                    style: context.matchText.label.copyWith(fontSize: 15),
                  ),
                  Text(
                    l10n.gameSetupRoundsNote(1, maxRounds, officialRounds),
                    style: context.matchText.caption.copyWith(
                      color: NightMatchColors.muted,
                    ),
                  ),
                ],
              ),
            ),
            _RoundButton(
              icon: AppIcons.minus,
              tooltip: l10n.roomRoundsLess,
              onPressed: rounds > 1 ? () => onChange(-1) : null,
            ),
            SizedBox(
              width: 44,
              child: Text(
                '$rounds',
                textAlign: TextAlign.center,
                style: context.matchText.digits.copyWith(
                  fontSize: 28,
                  color: NightMatchColors.accent,
                ),
              ),
            ),
            _RoundButton(
              icon: AppIcons.plus,
              tooltip: l10n.roomRoundsMore,
              onPressed: rounds < maxRounds ? () => onChange(1) : null,
            ),
          ],
        ),
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final AppIcons icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Material(
    color: NightMatchColors.raised,
    shape: const CircleBorder(side: BorderSide(color: NightMatchColors.line)),
    child: IconButton(
      tooltip: tooltip,
      constraints: const BoxConstraints.tightFor(width: 44, height: 44),
      icon: AppIcon(icon, size: 20),
      color: NightMatchColors.ink,
      disabledColor: NightMatchColors.disabled,
      onPressed: onPressed,
    ),
  );
}
