import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/games/one_two/domain/models/one_two_round.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The ball: the name the next answer must link to, big, and under it the match that brought it
/// here, in the colour of who returned it.
class OneTwoBallCard extends StatelessWidget {
  const OneTwoBallCard({
    required this.round,
    required this.youId,
    required this.isBallMine,
    super.key,
  });

  final OneTwoRound round;
  final String youId;

  /// Accent edge while the ball is yours to pass or to answer, orange otherwise.
  final bool isBallMine;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final last = round.chain.lastOrNull;
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: MatchSpacing.large,
        vertical: MatchSpacing.large,
      ),
      decoration: BoxDecoration(
        color: NightMatchColors.card,
        borderRadius: BorderRadius.circular(MatchRadius.large),
        border: Border.all(
          color: isBallMine ? NightMatchColors.accent : NightMatchColors.rival,
          width: 1.5,
        ),
      ),
      child: Column(
        children: [
          Text(
            round.ball.name,
            textAlign: TextAlign.center,
            style: context.matchText.headline.copyWith(
              fontSize: 32,
              height: 1.2,
            ),
          ),
          const SizedBox(height: MatchSpacing.small),
          Text(
            last?.evidence ?? l10n.oneTwoRallyStart,
            textAlign: TextAlign.center,
            style: context.matchText.caption.copyWith(
              fontSize: 12.5,
              height: 1.5,
              color: last == null
                  ? NightMatchColors.muted
                  : last.returnedBy == youId
                  ? NightMatchColors.accent
                  : NightMatchColors.rival,
            ),
          ),
        ],
      ),
    );
  }
}
