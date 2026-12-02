import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/pill.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The proof's card (`AuctionProve`, `AuctionAllIn`, `AuctionRivalProve`): who proves, the
/// clock, the list, how many names are found of the bid, and the strikes as red cards.
class AuctionProofHeader extends StatelessWidget {
  const AuctionProofHeader({
    required this.isMine,
    required this.isAllIn,
    required this.rivalName,
    required this.title,
    required this.found,
    required this.bid,
    required this.strikes,
    required this.maxWrong,
    required this.secondsLeft,
    required this.allInPoints,
    super.key,
  });

  final bool isMine;
  final bool isAllIn;
  final String rivalName;
  final String title;
  final int found;
  final int bid;
  final int strikes;
  final int maxWrong;
  final int secondsLeft;
  final int allInPoints;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final edge = isAllIn
        ? NightMatchColors.yellowCard
        : isMine
        ? NightMatchColors.accent.withValues(alpha: 0.55)
        : NightMatchColors.rival.withValues(alpha: 0.55);
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: 14,
        vertical: MatchSpacing.medium,
      ),
      decoration: BoxDecoration(
        color: NightMatchColors.card,
        borderRadius: BorderRadius.circular(MatchRadius.large),
        border: Border.all(color: edge, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Pill(
                    label: isAllIn
                        ? l10n.auctionProofAllIn(allInPoints)
                        : isMine
                        ? l10n.auctionProofMine(bid)
                        : l10n.auctionProofRival(rivalName, bid),
                    color: isAllIn || isMine
                        ? NightMatchColors.onAccent
                        : NightMatchColors.rival,
                    background: isAllIn
                        ? NightMatchColors.yellowCard
                        : isMine
                        ? NightMatchColors.accent
                        : NightMatchColors.raised,
                  ),
                ),
              ),
              Text(
                '00:${secondsLeft.toString().padLeft(2, '0')}',
                style: context.matchText.digits.copyWith(
                  fontSize: 22,
                  color: secondsLeft <= 5
                      ? NightMatchColors.wrong
                      : NightMatchColors.ink,
                ),
              ),
            ],
          ),
          const SizedBox(height: MatchSpacing.small),
          Text(
            title,
            style: context.matchText.label.copyWith(
              fontSize: 13.5,
              height: 1.4,
            ),
          ),
          const SizedBox(height: MatchSpacing.small),
          const Divider(height: 1, color: NightMatchColors.faintLine),
          const SizedBox(height: MatchSpacing.small),
          Row(
            children: [
              Text(
                l10n.auctionRequired,
                style: context.matchText.caption.copyWith(fontSize: 12),
              ),
              const SizedBox(width: MatchSpacing.small),
              Text(
                '$found / $bid',
                style: context.matchText.digits.copyWith(
                  fontSize: 20,
                  color: NightMatchColors.right,
                ),
              ),
              const Spacer(),
              Text(
                l10n.auctionStrikesLabel,
                style: context.matchText.caption.copyWith(fontSize: 12),
              ),
              const SizedBox(width: 6),
              for (var index = 0; index < maxWrong; index++)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 6),
                  child: Transform.rotate(
                    angle: -0.14,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: index < strikes
                            ? NightMatchColors.wrong
                            : NightMatchColors.raised,
                        borderRadius: BorderRadius.circular(3),
                        border: Border.all(
                          color: index < strikes
                              ? NightMatchColors.wrong
                              : NightMatchColors.chalk.withValues(alpha: 0.22),
                        ),
                      ),
                      child: const SizedBox(width: 12, height: 18),
                    ),
                  ),
                ),
              Text(
                '$strikes/$maxWrong',
                style: context.matchText.digits.copyWith(
                  fontSize: 14,
                  color: strikes > 0
                      ? NightMatchColors.wrong
                      : NightMatchColors.muted,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
