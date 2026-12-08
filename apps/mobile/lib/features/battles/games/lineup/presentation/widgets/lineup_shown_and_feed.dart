import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/models/entity_ref.dart';
import 'package:the_game/features/battles/games/lineup/presentation/widgets/lineup_feed_bar.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The 3 shown names card (`اتنين أساسيين.. وواحد إمبوستر`) and the live feed strip below it.
class LineupShownAndFeed extends StatelessWidget {
  const LineupShownAndFeed({
    required this.shown,
    required this.hasUsedYourAccusation,
    required this.accuseRightPoints,
    required this.accuseWrongPenalty,
    required this.feed,
    required this.roundMePoints,
    required this.roundRivalPoints,
    this.unmaskedFake,
    super.key,
  });

  final List<EntityRef> shown;
  final EntityRef? unmaskedFake;
  final bool hasUsedYourAccusation;
  final int accuseRightPoints;
  final int accuseWrongPenalty;
  final LineupFeedEntry feed;
  final int roundMePoints;
  final int roundRivalPoints;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final showTruth = unmaskedFake != null;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: 10,
            vertical: MatchSpacing.small,
          ),
          decoration: BoxDecoration(
            color: NightMatchColors.card,
            borderRadius: BorderRadius.circular(MatchRadius.medium),
            border: Border.all(color: NightMatchColors.line),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.lineupShownHeading,
                      style: context.matchText.caption.copyWith(
                        fontSize: 11.5,
                        color: NightMatchColors.ink,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Text(
                    hasUsedYourAccusation
                        ? l10n.lineupAccusationUsed
                        : l10n.lineupAccusationAvailable(
                            accuseRightPoints,
                            accuseWrongPenalty,
                          ),
                    style: context.matchText.caption.copyWith(
                      fontSize: 11.5,
                      color: hasUsedYourAccusation
                          ? NightMatchColors.muted
                          : NightMatchColors.accent,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  for (var i = 0; i < shown.length; i++) ...[
                    if (i > 0) const SizedBox(width: 6),
                    Expanded(
                      child: _ShownNameChip(
                        name: shown[i].name,
                        showTruth: showTruth,
                        isFake:
                            showTruth &&
                            shown[i].entityId == unmaskedFake!.entityId,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: MatchSpacing.small),
        LineupFeedBar(
          feed: feed,
          roundMePoints: roundMePoints,
          roundRivalPoints: roundRivalPoints,
        ),
      ],
    );
  }
}

class _ShownNameChip extends StatelessWidget {
  const _ShownNameChip({
    required this.name,
    required this.showTruth,
    required this.isFake,
  });

  final String name;
  final bool showTruth;
  final bool isFake;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final borderColor = !showTruth
        ? NightMatchColors.accent.withValues(alpha: 0.50)
        : isFake
        ? NightMatchColors.wrong.withValues(alpha: 0.55)
        : NightMatchColors.right.withValues(alpha: 0.45);
    return Container(
      height: 36,
      padding: const EdgeInsetsDirectional.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        color: NightMatchColors.raised,
        borderRadius: BorderRadius.circular(MatchRadius.small),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // A long name shrinks to fit the chip; it is never cut.
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                name,
                maxLines: 1,
                style: context.matchText.label.copyWith(
                  fontSize: 12.5,
                  color: isFake ? NightMatchColors.wrong : NightMatchColors.ink,
                  decoration: isFake ? TextDecoration.lineThrough : null,
                  decorationColor: NightMatchColors.wrong,
                ),
              ),
            ),
          ),
          if (showTruth) ...[
            const SizedBox(width: 4),
            Container(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: 5,
                vertical: 1,
              ),
              decoration: BoxDecoration(
                color: isFake ? NightMatchColors.wrong : NightMatchColors.right,
                borderRadius: BorderRadius.circular(MatchRadius.pill),
              ),
              child: Text(
                isFake ? l10n.lineupFakeTag : l10n.lineupStarterTag,
                style: context.matchText.caption.copyWith(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w600,
                  color: NightMatchColors.pitchNight,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
