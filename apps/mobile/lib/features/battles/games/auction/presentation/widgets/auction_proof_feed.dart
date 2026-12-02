import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/games/auction/domain/events/auction_events.dart';
import 'package:the_game/features/battles/games/auction/domain/models/auction_round.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// What the last answer means, in the banner under the proof's card (`AuctionProve`).
class AuctionProofBanner extends StatelessWidget {
  const AuctionProofBanner({
    required this.title,
    required this.body,
    required this.isGold,
    super.key,
  });

  final String title;
  final String? body;

  /// The all-in's banner is gold; a strike's is red.
  final bool isGold;

  @override
  Widget build(BuildContext context) {
    final color = isGold ? NightMatchColors.yellowCard : NightMatchColors.wrong;
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: 14,
          vertical: 10,
        ),
        decoration: BoxDecoration(
          color: NightMatchColors.card,
          borderRadius: BorderRadius.circular(MatchRadius.medium),
          border: Border.all(color: color.withValues(alpha: 0.5)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.only(top: 2),
              child: Transform.rotate(
                angle: -0.17,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(3),
                  ),
                  child: const SizedBox(width: 13, height: 18),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: context.matchText.label.copyWith(fontSize: 13.5),
                  ),
                  if (body != null)
                    Text(
                      body!,
                      style: context.matchText.caption.copyWith(
                        fontSize: 12,
                        height: 1.4,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "الإجابات مباشر للاتنين": every answer of the proof as it comes, newest first. A wrong name
/// shows only when the server sends it (`showWrongAnswers`).
class AuctionProofFeed extends StatelessWidget {
  const AuctionProofFeed({
    required this.answers,
    required this.hint,
    super.key,
  });

  final List<AuctionAnswered> answers;
  final String hint;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: 14,
        vertical: MatchSpacing.medium,
      ),
      decoration: BoxDecoration(
        color: NightMatchColors.card,
        borderRadius: BorderRadius.circular(MatchRadius.large),
        border: Border.all(color: NightMatchColors.faintLine),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.auctionFeedTitle,
                  style: context.matchText.label.copyWith(
                    fontSize: 12,
                    color: NightMatchColors.muted,
                  ),
                ),
              ),
              Text(
                hint,
                style: context.matchText.caption.copyWith(fontSize: 11),
              ),
            ],
          ),
          const SizedBox(height: MatchSpacing.small),
          for (final answer in answers.reversed) _FeedRow(answer: answer),
        ],
      ),
    );
  }
}

class _FeedRow extends StatelessWidget {
  const _FeedRow({required this.answer});

  final AuctionAnswered answer;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isRight = answer.outcome == AuctionAnswerOutcome.correct;
    final badge = isRight
        ? l10n.auctionBadgeRight
        : answer.outcome == AuctionAnswerOutcome.repeated
        ? l10n.auctionBadgeRepeated
        : l10n.auctionBadgeWrong;
    final color = isRight ? NightMatchColors.right : NightMatchColors.wrong;
    return Container(
      margin: const EdgeInsetsDirectional.only(bottom: 6),
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: 10,
        vertical: MatchSpacing.small,
      ),
      decoration: BoxDecoration(
        color: NightMatchColors.raised,
        borderRadius: BorderRadius.circular(MatchRadius.small + 2),
        border: Border.all(
          color: color.withValues(alpha: isRight ? 0.25 : 0.45),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              answer.player?.name ?? l10n.auctionFeedWrongUnnamed,
              style: context.matchText.label.copyWith(fontSize: 14),
            ),
          ),
          Container(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: 9,
              vertical: 2,
            ),
            decoration: BoxDecoration(
              color: isRight ? NightMatchColors.raisedHigh : null,
              borderRadius: BorderRadius.circular(MatchRadius.pill),
            ),
            child: Text(
              badge,
              style: context.matchText.label.copyWith(
                fontSize: 11,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
