import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Shown instead of the answer bar while the rival is on turn: "كريم بيكتب إجابته…" and the
/// rival's turn clock (`MinesPlay.dc.html`, `botTurn`).
class MinesRivalWaitingCard extends StatelessWidget {
  const MinesRivalWaitingCard({
    required this.rivalName,
    required this.turnClock,
    super.key,
  });

  final String rivalName;
  final String turnClock;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        MatchSpacing.extraLarge,
        0,
        MatchSpacing.extraLarge,
        MatchSpacing.large + MediaQuery.paddingOf(context).bottom,
      ),
      child: Container(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: MatchSpacing.large,
          vertical: 14,
        ),
        decoration: BoxDecoration(
          color: NightMatchColors.card,
          borderRadius: BorderRadius.circular(MatchRadius.large),
          border: Border.all(
            color: NightMatchColors.rival.withValues(alpha: 0.35),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                l10n.minesRivalWaiting(rivalName),
                style: context.matchText.label.copyWith(
                  color: NightMatchColors.rival,
                ),
              ),
            ),
            const SizedBox(width: MatchSpacing.small),
            Text(
              turnClock,
              style: context.matchText.digits.copyWith(
                fontSize: 18,
                color: NightMatchColors.rival,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
