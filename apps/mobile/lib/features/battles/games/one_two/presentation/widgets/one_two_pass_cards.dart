import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The pass you must return (`OneTwoReceive`): who passed it (or that it passed itself at the
/// deadline) and the question; the answer bar sits below the screen.
class OneTwoReceiveCard extends StatelessWidget {
  const OneTwoReceiveCard({
    required this.question,
    required this.rivalName,
    required this.isRandom,
    super.key,
  });

  final String question;
  final String rivalName;
  final bool isRandom;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: MatchSpacing.large,
          vertical: 14,
        ),
        decoration: BoxDecoration(
          color: NightMatchColors.card,
          borderRadius: BorderRadius.circular(MatchRadius.large),
          border: Border.all(color: NightMatchColors.accent, width: 1.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isRandom
                  ? l10n.oneTwoPassedToYouRandom(rivalName)
                  : l10n.oneTwoPassedToYou(rivalName),
              style: context.matchText.label.copyWith(
                fontSize: 12,
                color: NightMatchColors.accent,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              question,
              style: context.matchText.headline.copyWith(
                fontSize: 25,
                height: 1.3,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              l10n.oneTwoReceiveNote,
              style: context.matchText.caption.copyWith(
                fontSize: 12,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The pass you sent (`OneTwoRivalAnswering`): the question, three dots, and how the rival can
/// still drop it.
class OneTwoRivalAnsweringCard extends StatelessWidget {
  const OneTwoRivalAnsweringCard({
    required this.question,
    required this.rivalName,
    required this.isRandom,
    super.key,
  });

  final String question;
  final String rivalName;
  final bool isRandom;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsetsDirectional.all(MatchSpacing.large),
      decoration: BoxDecoration(
        color: NightMatchColors.card,
        borderRadius: BorderRadius.circular(MatchRadius.large),
        border: Border.all(
          color: NightMatchColors.rival.withValues(alpha: 0.55),
          width: 1.5,
        ),
      ),
      child: Column(
        children: [
          Text(
            isRandom
                ? l10n.oneTwoSentToRivalRandom
                : l10n.oneTwoSentToRival(rivalName),
            textAlign: TextAlign.center,
            style: context.matchText.caption.copyWith(fontSize: 12),
          ),
          const SizedBox(height: 10),
          Text(
            question,
            textAlign: TextAlign.center,
            style: context.matchText.headline.copyWith(
              fontSize: 24,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 10),
          ExcludeSemantics(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (final alpha in const [1.0, 0.6, 0.3]) ...[
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: NightMatchColors.rival.withValues(alpha: alpha),
                      shape: BoxShape.circle,
                    ),
                    child: const SizedBox.square(dimension: 10),
                  ),
                  if (alpha != 0.3) const SizedBox(width: 6),
                ],
              ],
            ),
          ),
          const SizedBox(height: 10),
          Text(
            l10n.oneTwoRivalTyping(rivalName),
            textAlign: TextAlign.center,
            style: context.matchText.caption.copyWith(
              fontSize: 12.5,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
