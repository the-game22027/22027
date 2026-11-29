import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/match_buttons.dart';
import 'package:the_game/core/design/components/solid_card.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The fastest way in (artboard `PlayHome`): a random match of three segments, a bot if nobody
/// is around.
class RandomMatchCard extends StatelessWidget {
  const RandomMatchCard({required this.onPlay, super.key});

  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SolidCard(
      isHighlighted: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.playRandomMatchTitle,
            style: context.matchText.label.copyWith(fontSize: 18),
          ),
          const SizedBox(height: MatchSpacing.tiny + 2),
          Text(
            l10n.playRandomMatchBody,
            style: context.matchText.body.copyWith(
              fontSize: 14,
              height: 1.6,
              color: NightMatchColors.muted,
            ),
          ),
          const SizedBox(height: MatchSpacing.large),
          AmberButton(
            key: const Key('play-random-match'),
            label: l10n.playNowButton,
            onPressed: onPlay,
          ),
        ],
      ),
    );
  }
}
