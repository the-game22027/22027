import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Top category, countdown, and wrong-tries header card during `MINES` burying.
class MinesBuryHeaderCard extends StatelessWidget {
  const MinesBuryHeaderCard({
    required this.category,
    required this.answerCount,
    required this.minesTotal,
    required this.clockText,
    required this.clockColor,
    required this.wrongTriesLeft,
    required this.maxWrongTries,
    super.key,
  });

  final String category;
  final int answerCount;

  /// `null` leaves out the "bury N mines" badge: the server has not said how many.
  final int? minesTotal;
  final String clockText;
  final Color clockColor;
  final int? wrongTriesLeft;

  /// The server's `burying.maxWrongTries`; `null` shows the tries left alone.
  final int? maxWrongTries;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: MatchSpacing.large,
        vertical: 14,
      ),
      decoration: BoxDecoration(
        color: NightMatchColors.card,
        borderRadius: BorderRadius.circular(MatchRadius.large),
        border: Border.all(
          color: NightMatchColors.accent.withValues(alpha: 0.45),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (minesTotal case final count?)
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: NightMatchColors.raised,
                    borderRadius: BorderRadius.circular(MatchRadius.pill),
                  ),
                  child: Padding(
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.crisis_alert_rounded,
                          size: 14,
                          color: NightMatchColors.accent,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          l10n.minesBuryBadge(count),
                          style: context.matchText.caption.copyWith(
                            color: NightMatchColors.accent,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                const SizedBox.shrink(),
              Text(
                clockText,
                style: context.matchText.digits.copyWith(
                  fontSize: 22,
                  color: clockColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: MatchSpacing.small),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: Text(
                  category,
                  style: context.matchText.headlineLarge.copyWith(
                    fontSize: 28,
                    height: 1.15,
                  ),
                ),
              ),
              const SizedBox(width: MatchSpacing.small),
              Text(
                l10n.minesBuryCount(answerCount),
                style: context.matchText.caption,
              ),
            ],
          ),
          const SizedBox(height: MatchSpacing.small),
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.minesBuryHint,
                  style: context.matchText.caption,
                ),
              ),
              if (wrongTriesLeft case final left?) ...[
                const SizedBox(width: MatchSpacing.small),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: NightMatchColors.raised,
                    borderRadius: BorderRadius.circular(MatchRadius.pill),
                  ),
                  child: Padding(
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: MatchSpacing.small,
                      vertical: 2,
                    ),
                    child: Text(
                      switch (maxWrongTries) {
                        final max? => l10n.minesBuryWrongTriesOfMax(left, max),
                        null => l10n.minesBuryWrongTries(left),
                      },
                      style: context.matchText.caption.copyWith(
                        color: left <= 1
                            ? NightMatchColors.wrong
                            : NightMatchColors.ink,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
