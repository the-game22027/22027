import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/glass_edge.dart';
import 'package:the_game/core/design/components/match_buttons.dart';
import 'package:the_game/core/design/icons/app_icon.dart';
import 'package:the_game/core/design/icons/app_icons.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The heart of the app (PO, 2026-12-01): the random match against a real player, the one that
/// counts for the ranking. A lit hero card with an amber glow, that it counts, a big title, the
/// three games still hidden (drawn when it starts, `08` §19.3), and the play button.
class RandomMatchCard extends StatelessWidget {
  const RandomMatchCard({required this.onPlay, super.key});

  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = context.matchText;
    return GlassEdge(
      borderRadius: BorderRadius.circular(MatchRadius.large + 4),
      edgeColor: NightMatchColors.amber,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const AlignmentDirectional(0.9, -1.1),
            radius: 1.3,
            colors: [
              NightMatchColors.amber.withValues(alpha: 0.22),
              NightMatchColors.amber.withValues(alpha: 0),
            ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(20, 18, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _RankedChip(label: l10n.playRandomRankedChip),
                  const Spacer(),
                  _HiddenGames(label: l10n.playRandomHiddenGamesLabel),
                ],
              ),
              const SizedBox(height: MatchSpacing.large),
              Text(
                l10n.playRandomMatchTitle,
                style: text.headline.copyWith(fontSize: 38, height: 1.1),
              ),
              const SizedBox(height: MatchSpacing.small),
              Text(
                l10n.playRandomMatchBody,
                style: text.body.copyWith(
                  fontSize: 14,
                  height: 1.6,
                  color: NightMatchColors.muted,
                ),
              ),
              const SizedBox(height: MatchSpacing.extraLarge),
              AmberButton(
                key: const Key('play-random-match'),
                label: l10n.playNowButton,
                icon: AppIcons.ballHeavy,
                onPressed: onPlay,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// It counts: a small amber chip with a trophy.
class _RankedChip extends StatelessWidget {
  const _RankedChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: NightMatchColors.amber.withValues(alpha: 0.14),
      borderRadius: BorderRadius.circular(MatchRadius.pill),
      border: Border.all(color: NightMatchColors.amber.withValues(alpha: 0.5)),
    ),
    child: Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: 10,
        vertical: 4,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const AppIcon(
            AppIcons.trophy,
            size: 14,
            color: NightMatchColors.amber,
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: context.matchText.caption.copyWith(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: NightMatchColors.amber,
            ),
          ),
        ],
      ),
    ),
  );
}

/// Three face-down tiles: the match's three games are drawn only when it starts.
class _HiddenGames extends StatelessWidget {
  const _HiddenGames({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => Semantics(
    label: label,
    excludeSemantics: true,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var index = 0; index < 3; index++) ...[
          if (index > 0) const SizedBox(width: 6),
          Container(
            width: 30,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: NightMatchColors.raisedHigh,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: NightMatchColors.line),
            ),
            child: Text(
              '?',
              style: context.matchText.digits.copyWith(
                fontSize: 18,
                color: NightMatchColors.muted,
              ),
            ),
          ),
        ],
      ],
    ),
  );
}
