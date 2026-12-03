import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/pill.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/games/one_two/domain/models/one_two_round.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// "الكورة دلوقتي" in `OneTwoPlay`: the name the next answer must link to, whether it is a
/// player or a club, and who returned it with the match that proves it.
class OneTwoBallCard extends StatelessWidget {
  const OneTwoBallCard({
    required this.round,
    required this.youId,
    required this.rivalName,
    required this.isBallMine,
    super.key,
  });

  final OneTwoRound round;
  final String youId;
  final String rivalName;

  /// Accent edge while the ball is yours to pass or to answer, orange otherwise.
  final bool isBallMine;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final last = round.chain.lastOrNull;
    final isLastMine = last?.returnedBy == youId;
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: 14,
        vertical: MatchSpacing.medium,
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.oneTwoBallTitle,
                  style: context.matchText.caption.copyWith(fontSize: 12),
                ),
              ),
              Pill(
                label: round.isBallClub
                    ? l10n.oneTwoBallClub
                    : l10n.oneTwoBallPlayer,
                background: NightMatchColors.raisedHigh,
                compact: true,
              ),
            ],
          ),
          const SizedBox(height: MatchSpacing.tiny),
          Text(
            round.ball.name,
            style: context.matchText.headline.copyWith(
              fontSize: 32,
              height: 1.2,
            ),
          ),
          const SizedBox(height: MatchSpacing.tiny),
          Text(
            last == null
                ? l10n.oneTwoRallyStart
                : l10n.oneTwoCameFrom(
                    isLastMine ? l10n.oneTwoYou : rivalName,
                    last.evidence,
                  ),
            style: context.matchText.caption.copyWith(
              fontSize: 12,
              height: 1.5,
              color: last == null
                  ? NightMatchColors.muted
                  : isLastMine
                  ? NightMatchColors.accent
                  : NightMatchColors.rival,
            ),
          ),
        ],
      ),
    );
  }
}
