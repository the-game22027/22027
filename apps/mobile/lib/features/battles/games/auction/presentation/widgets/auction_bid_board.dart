import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/pill.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/games/auction/domain/models/auction_round.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The bidding board (`AuctionBid`): whose turn, the clock, the highest bid out of the list's
/// size, who holds it, and every bid so far.
class AuctionBidBoard extends StatelessWidget {
  const AuctionBidBoard({
    required this.round,
    required this.youId,
    required this.rivalName,
    required this.minBid,
    required this.secondsLeft,
    super.key,
  });

  final AuctionRound round;
  final String youId;
  final String rivalName;
  final int minBid;
  final int secondsLeft;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final listSize = round.lists[round.pickedList ?? 0].answerCount;
    final isMyTurn = round.turnParticipantId == youId;
    final bid = round.currentBid;
    final holderIsMe = round.currentBidderId == youId;
    final turnColor = isMyTurn
        ? NightMatchColors.accent
        : NightMatchColors.rival;
    return Container(
      padding: const EdgeInsetsDirectional.all(MatchSpacing.large),
      decoration: BoxDecoration(
        color: NightMatchColors.card,
        borderRadius: BorderRadius.circular(MatchRadius.large + 2),
        border: Border.all(
          color: turnColor.withValues(alpha: 0.55),
          width: 1.5,
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Pill(
                    label: isMyTurn
                        ? l10n.auctionBidMyTurn
                        : l10n.auctionBidRivalTurn(rivalName),
                    color: isMyTurn
                        ? NightMatchColors.onAccent
                        : NightMatchColors.pitchNight,
                    background: turnColor,
                  ),
                ),
              ),
              Text(
                '00:${secondsLeft.toString().padLeft(2, '0')}',
                style: context.matchText.digits.copyWith(
                  fontSize: 22,
                  color: secondsLeft <= 3
                      ? NightMatchColors.wrong
                      : NightMatchColors.ink,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            bid == null
                ? l10n.auctionBidHeaderOpen(minBid)
                : l10n.auctionBidHeaderTop,
            style: context.matchText.caption.copyWith(fontSize: 13),
          ),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  '${bid ?? '–'}',
                  style: context.matchText.digits.copyWith(
                    fontSize: 64,
                    height: 1,
                    color: bid == null
                        ? NightMatchColors.muted
                        : holderIsMe
                        ? NightMatchColors.accent
                        : NightMatchColors.rival,
                  ),
                ),
                const SizedBox(width: MatchSpacing.small),
                Text(
                  '/ $listSize',
                  style: context.matchText.digits.copyWith(
                    fontSize: 22,
                    color: NightMatchColors.muted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Text(
            bid == null
                ? l10n.auctionBidderNone
                : holderIsMe
                ? l10n.auctionBidderYou
                : l10n.auctionBidderRival(rivalName),
            style: context.matchText.caption.copyWith(fontSize: 12),
          ),
          const SizedBox(height: MatchSpacing.small),
          const Divider(height: 1, color: NightMatchColors.faintLine),
          const SizedBox(height: MatchSpacing.small),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 6,
            runSpacing: 6,
            children: [
              if (round.bids.isEmpty)
                _HistoryChip(
                  l10n.auctionBidHistoryEmpty(minBid),
                  NightMatchColors.muted,
                  NightMatchColors.chalk.withValues(alpha: 0.12),
                )
              else
                for (final bid in round.bids)
                  _HistoryChip(
                    l10n.auctionBidHistoryEntry(
                      bid.participantId == youId
                          ? l10n.auctionTagYou
                          : rivalName,
                      bid.amount,
                    ),
                    bid.participantId == youId
                        ? NightMatchColors.accent
                        : NightMatchColors.rival,
                    (bid.participantId == youId
                            ? NightMatchColors.accent
                            : NightMatchColors.rival)
                        .withValues(alpha: 0.4),
                  ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HistoryChip extends StatelessWidget {
  const _HistoryChip(this.label, this.color, this.border);

  final String label;
  final Color color;
  final Color border;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsetsDirectional.symmetric(horizontal: 10, vertical: 3),
    decoration: BoxDecoration(
      color: NightMatchColors.raised,
      borderRadius: BorderRadius.circular(MatchRadius.pill),
      border: Border.all(color: border),
    ),
    child: Text(
      label,
      style: context.matchText.label.copyWith(fontSize: 12, color: color),
    ),
  );
}
