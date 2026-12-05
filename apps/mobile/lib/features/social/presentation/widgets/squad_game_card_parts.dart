import 'package:flutter/material.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// How well the currently picked Squad group fits a party game (`SquadNext.dc.html`).
class SquadGameFit {
  const SquadGameFit({
    required this.statusLabel,
    required this.chipFill,
    required this.chipInk,
    required this.borderColor,
  });

  final String statusLabel;
  final Color chipFill;
  final Color chipInk;
  final Color borderColor;
}

SquadGameFit describeSquadGameFit({
  required int playerCount,
  required int minPlayers,
  required int maxPlayers,
  required AppLocalizations l10n,
}) {
  if (playerCount < minPlayers) {
    return SquadGameFit(
      statusLabel: l10n.squadGameNeedMoreChip(minPlayers - playerCount),
      chipFill: NightMatchColors.rival.withValues(alpha: 0.16),
      chipInk: NightMatchColors.rival,
      borderColor: NightMatchColors.faintLine,
    );
  }
  if (playerCount > maxPlayers) {
    return SquadGameFit(
      statusLabel: l10n.squadGameTooManyChip(maxPlayers),
      chipFill: NightMatchColors.wrong.withValues(alpha: 0.16),
      chipInk: NightMatchColors.wrong,
      borderColor: NightMatchColors.faintLine,
    );
  }
  return SquadGameFit(
    statusLabel: l10n.squadGameReadyChip(playerCount),
    chipFill: NightMatchColors.right.withValues(alpha: 0.16),
    chipInk: NightMatchColors.right,
    borderColor: NightMatchColors.right.withValues(alpha: 0.40),
  );
}

class SquadGameFitChip extends StatelessWidget {
  const SquadGameFitChip({required this.fit, super.key});

  final SquadGameFit fit;

  @override
  Widget build(BuildContext context) => Container(
    height: 26,
    padding: const EdgeInsetsDirectional.symmetric(horizontal: 10),
    decoration: BoxDecoration(
      color: fit.chipFill,
      borderRadius: BorderRadius.circular(MatchRadius.pill),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          fit.statusLabel,
          style: context.matchText.label.copyWith(
            fontSize: 12,
            color: fit.chipInk,
            height: 1.1,
          ),
        ),
      ],
    ),
  );
}
