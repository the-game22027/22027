import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/pill.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/games/auction/domain/models/auction_round.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Picking the list (`AuctionPlay`, its `pick` state): who picks, the three lists with their
/// answer counts (shown to both, DEC-76) and the rules in a line. Only the picker may tap.
class AuctionPickView extends StatelessWidget {
  const AuctionPickView({
    required this.lists,
    required this.isMyPick,
    required this.rivalName,
    required this.secondsLeft,
    required this.minBid,
    required this.allInPoints,
    required this.targetScore,
    required this.onPick,
    super.key,
  });

  final List<AuctionListOffer> lists;
  final bool isMyPick;
  final String rivalName;
  final int secondsLeft;
  final int minBid;
  final int allInPoints;
  final int? targetScore;

  /// Null while a pick is being sent, or when it is the rival's.
  final ValueChanged<int>? onPick;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final accent = isMyPick ? NightMatchColors.accent : NightMatchColors.rival;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: MatchSpacing.large,
            vertical: 14,
          ),
          decoration: BoxDecoration(
            color: NightMatchColors.card,
            borderRadius: BorderRadius.circular(MatchRadius.large),
            border: Border.all(color: accent.withValues(alpha: 0.45)),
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
                        label: isMyPick
                            ? l10n.auctionChipMyPick
                            : l10n.auctionChipRivalPick(rivalName),
                        color: isMyPick
                            ? NightMatchColors.onAccent
                            : NightMatchColors.pitchNight,
                        background: accent,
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
              const SizedBox(height: 6),
              Text(
                isMyPick
                    ? l10n.auctionPickTitle
                    : l10n.auctionRivalPickTitle(rivalName),
                style: context.matchText.headline.copyWith(
                  fontSize: 26,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                isMyPick ? l10n.auctionPickNote : l10n.auctionRivalPickNote,
                style: context.matchText.caption.copyWith(fontSize: 12),
              ),
            ],
          ),
        ),
        const SizedBox(height: MatchSpacing.medium),
        for (final (index, list) in lists.indexed) ...[
          if (index > 0) const SizedBox(height: MatchSpacing.medium),
          Material(
            color: NightMatchColors.card,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(MatchRadius.large),
              side: const BorderSide(color: NightMatchColors.line),
            ),
            child: InkWell(
              onTap: onPick == null || !isMyPick ? null : () => onPick!(index),
              borderRadius: BorderRadius.circular(MatchRadius.large),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 112),
                child: Padding(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: MatchSpacing.large,
                    vertical: 14,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              l10n.auctionListNo(index + 1),
                              style: context.matchText.label.copyWith(
                                fontSize: 12,
                                color: NightMatchColors.muted,
                              ),
                            ),
                          ),
                          Pill(
                            label: l10n.auctionListCount(list.answerCount),
                            color: NightMatchColors.accent,
                            background: NightMatchColors.raisedHigh,
                          ),
                        ],
                      ),
                      const SizedBox(height: MatchSpacing.small),
                      Text(
                        list.title,
                        style: context.matchText.label.copyWith(
                          fontSize: 16,
                          height: 1.45,
                        ),
                      ),
                      const SizedBox(height: MatchSpacing.small),
                      Text(
                        l10n.auctionListBidRange(
                          minBid,
                          list.answerCount,
                          allInPoints,
                        ),
                        style: context.matchText.caption.copyWith(fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
        const SizedBox(height: MatchSpacing.medium),
        Container(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: 14,
            vertical: MatchSpacing.medium,
          ),
          decoration: BoxDecoration(
            color: NightMatchColors.card,
            borderRadius: BorderRadius.circular(MatchRadius.medium),
            border: Border.all(color: NightMatchColors.faintLine),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  l10n.auctionPickFooter(minBid),
                  style: context.matchText.caption.copyWith(fontSize: 12),
                ),
              ),
              if (targetScore != null)
                Text(
                  l10n.auctionPickFooterTarget(targetScore!),
                  style: context.matchText.digits.copyWith(
                    fontSize: 14,
                    color: NightMatchColors.accent,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
