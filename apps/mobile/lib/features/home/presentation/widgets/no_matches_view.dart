import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/match_buttons.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Empty-day view (`NoMatches.dc.html`) plus the light saved-prediction banner (`Main.dc.html`).
class NoMatchesView extends StatelessWidget {
  const NoMatchesView({required this.onPlayPressed, super.key});

  final VoidCallback onPlayPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.sports_soccer_outlined,
                size: 56,
                color: NightMatchColors.muted.withValues(alpha: 0.75),
              ),
              const SizedBox(height: MatchSpacing.medium),
              Text(
                l10n.matchesEmptyDayTitle,
                textAlign: TextAlign.center,
                style: context.matchText.headline.copyWith(
                  fontSize: 28,
                  height: 1.25,
                ),
              ),
              const SizedBox(height: MatchSpacing.medium),
              Text(
                l10n.matchesEmptyDayBody,
                textAlign: TextAlign.center,
                style: context.matchText.body.copyWith(
                  fontSize: 17,
                  height: 1.65,
                  color: NightMatchColors.muted,
                ),
              ),
              const SizedBox(height: 20),
              AmberButton(
                label: l10n.matchesEmptyPlayButton,
                onPressed: onPlayPressed,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Floating light confirmation toast shown after `+ / −` auto-saves a prediction (`Main.dc.html`).
class PredictionSavedToast extends StatelessWidget {
  const PredictionSavedToast({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      liveRegion: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: NightMatchColors.ink,
          borderRadius: BorderRadius.circular(MatchRadius.medium),
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: MatchSpacing.large,
            vertical: MatchSpacing.medium,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.predictionsSavedToastTitle,
                style: context.matchText.button.copyWith(
                  color: NightMatchColors.pitchNight,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                l10n.predictionsSavedToastBody,
                style: context.matchText.caption.copyWith(
                  color: NightMatchColors.card,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
