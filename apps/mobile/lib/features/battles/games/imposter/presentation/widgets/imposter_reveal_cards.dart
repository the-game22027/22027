import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Right after the vote (`ImposterCaught`): whether the imposter was caught, and while a caught
/// imposter guesses, that the round may still go back to them.
class ImposterRevealCard extends StatelessWidget {
  const ImposterRevealCard({
    required this.title,
    required this.line,
    required this.isGood,
    required this.isGuessing,
    super.key,
  });

  final String title;
  final String line;

  /// Green when the reveal is good for you, red otherwise.
  final bool isGood;
  final bool isGuessing;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final color = isGood ? NightMatchColors.right : NightMatchColors.wrong;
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
          border: Border.all(color: color.withValues(alpha: 0.55), width: 1.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: context.matchText.headline.copyWith(
                fontSize: 30,
                height: 1.15,
                color: color,
              ),
            ),
            const SizedBox(height: MatchSpacing.small),
            Text(
              line,
              style: context.matchText.body.copyWith(
                fontSize: 13,
                height: 1.6,
                color: Color.lerp(
                  NightMatchColors.muted,
                  NightMatchColors.ink,
                  0.5,
                ),
              ),
            ),
            if (isGuessing) ...[
              const SizedBox(height: MatchSpacing.small),
              Text(
                l10n.imposterGuessWaiting,
                style: context.matchText.caption.copyWith(fontSize: 12.5),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// You were caught (`ImposterLastGuess`): one last chance to name the secret; the answer bar
/// sits below the screen.
class ImposterMyGuessCard extends StatelessWidget {
  const ImposterMyGuessCard({required this.guessPoints, super.key});

  final int guessPoints;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: MatchSpacing.large,
          vertical: MatchSpacing.medium,
        ),
        decoration: BoxDecoration(
          color: NightMatchColors.card,
          borderRadius: BorderRadius.circular(MatchRadius.large),
          border: Border.all(color: NightMatchColors.wrong, width: 1.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.imposterYouCaught,
              style: context.matchText.headline.copyWith(
                fontSize: 26,
                height: 1.2,
                color: NightMatchColors.wrong,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              l10n.imposterGuessNote(guessPoints),
              style: context.matchText.body.copyWith(
                fontSize: 12.5,
                height: 1.6,
                color: Color.lerp(
                  NightMatchColors.muted,
                  NightMatchColors.ink,
                  0.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
