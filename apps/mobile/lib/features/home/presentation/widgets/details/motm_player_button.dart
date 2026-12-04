import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/home/domain/models/hub_match_facts_models.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// One player of the MOTM picker: shirt number on a disc (dashed for the bench) and the name.
class MotmPlayerButton extends StatelessWidget {
  const MotmPlayerButton({
    required this.player,
    required this.isBench,
    required this.isPicked,
    required this.onPressed,
    super.key,
  });

  final HubLineupPlayer player;
  final bool isBench;
  final bool isPicked;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final disc = isBench ? 36.0 : 44.0;
    return Semantics(
      button: true,
      selected: isPicked,
      label: isBench
          ? '${player.name} · ${l10n.matchDetailsBench}'
          : player.name,
      excludeSemantics: true,
      child: Material(
        color: isPicked ? NightMatchColors.raisedHigh : NightMatchColors.raised,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(MatchRadius.medium),
          side: BorderSide(
            color: isPicked
                ? NightMatchColors.accent
                : NightMatchColors.faintLine,
            width: isPicked ? 1.5 : 1,
          ),
        ),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(MatchRadius.medium),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              vertical: MatchSpacing.small,
              horizontal: 2,
            ),
            child: Column(
              children: [
                Container(
                  width: disc,
                  height: disc,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: NightMatchColors.card,
                    border: Border.all(
                      color: isPicked
                          ? NightMatchColors.accent
                          : NightMatchColors.line,
                      width: isBench ? 1.5 : 2,
                    ),
                  ),
                  child: Text(
                    player.shirtNumber?.toString() ?? '–',
                    style: context.matchText.digits.copyWith(
                      fontSize: isBench ? 13 : 14,
                      color: NightMatchColors.chalk,
                    ),
                  ),
                ),
                const SizedBox(height: MatchSpacing.tiny),
                Text(
                  player.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.matchText.label.copyWith(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
