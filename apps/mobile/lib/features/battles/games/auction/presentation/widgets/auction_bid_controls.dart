import 'package:flutter/material.dart';

import 'package:the_game/core/design/icons/app_icons.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/games/auction/presentation/widgets/auction_step_button.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Your bidding turn (`AuctionBid`): − and + around the number, "كله يا عم!", the bid button,
/// and "اتفضل ورّيني" once there is a bid to call. The server refuses a bid that is too low or
/// too high; the stepper only keeps the number inside the list's size.
class AuctionBidControls extends StatelessWidget {
  const AuctionBidControls({
    required this.draftBid,
    required this.listSize,
    required this.minBid,
    required this.currentBid,
    required this.allInPoints,
    required this.onChange,
    required this.onBid,
    required this.onCall,
    super.key,
  });

  final int draftBid;
  final int listSize;
  final int minBid;
  final int? currentBid;
  final int allInPoints;
  final ValueChanged<int> onChange;
  final ValueChanged<int>? onBid;
  final VoidCallback? onCall;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final floor = (currentBid ?? minBid - 1) + 1;
    final isAllIn = draftBid >= listSize;
    final accent = isAllIn
        ? NightMatchColors.yellowCard
        : NightMatchColors.accent;
    return Container(
      padding: const EdgeInsetsDirectional.all(14),
      decoration: BoxDecoration(
        color: NightMatchColors.card,
        borderRadius: BorderRadius.circular(MatchRadius.large + 2),
        border: Border.all(color: NightMatchColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              AuctionStepButton(
                icon: AppIcons.minus,
                label: l10n.auctionBidLess,
                onTap: draftBid > floor ? () => onChange(draftBid - 1) : null,
              ),
              ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 52),
                child: Text(
                  '$draftBid',
                  textAlign: TextAlign.center,
                  style: context.matchText.digits.copyWith(
                    fontSize: 34,
                    color: accent,
                  ),
                ),
              ),
              AuctionStepButton(
                icon: AppIcons.plus,
                label: l10n.auctionBidMore,
                onTap: draftBid < listSize
                    ? () => onChange(draftBid + 1)
                    : null,
              ),
              const Spacer(),
              OutlinedButton(
                onPressed: () => onChange(listSize),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 48),
                  foregroundColor: NightMatchColors.yellowCard,
                  backgroundColor: NightMatchColors.raisedHigh,
                  side: const BorderSide(
                    color: NightMatchColors.yellowCard,
                    width: 1.5,
                  ),
                ),
                child: Text(l10n.auctionAllInButton(listSize)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          FilledButton(
            onPressed: onBid == null ? null : () => onBid!(draftBid),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              backgroundColor: accent,
              foregroundColor: NightMatchColors.onAccent,
            ),
            child: Text(
              isAllIn
                  ? l10n.auctionBidAllInButton(draftBid, allInPoints)
                  : l10n.auctionBidButton(draftBid),
              style: context.matchText.button.copyWith(
                color: NightMatchColors.onAccent,
              ),
            ),
          ),
          if (currentBid != null && onCall != null) ...[
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: onCall,
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
                foregroundColor: NightMatchColors.ink,
                backgroundColor: NightMatchColors.raised,
                side: BorderSide(
                  color: NightMatchColors.rival.withValues(alpha: 0.45),
                ),
              ),
              child: Text(l10n.auctionCallButton(currentBid!)),
            ),
          ],
          const SizedBox(height: MatchSpacing.small),
          Text(
            currentBid != null
                ? l10n.auctionTimeoutHintCall
                : l10n.auctionTimeoutHintOpen(minBid),
            textAlign: TextAlign.center,
            style: context.matchText.caption.copyWith(fontSize: 11.5),
          ),
        ],
      ),
    );
  }
}

/// While the rival decides (`AuctionBid`, their turn).
class AuctionRivalThinking extends StatelessWidget {
  const AuctionRivalThinking({required this.rivalName, super.key});

  final String rivalName;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsetsDirectional.all(MatchSpacing.large),
    decoration: BoxDecoration(
      color: NightMatchColors.card,
      borderRadius: BorderRadius.circular(MatchRadius.large),
      border: Border.all(color: NightMatchColors.rival.withValues(alpha: 0.40)),
    ),
    child: Text(
      AppLocalizations.of(context).auctionRivalThinking(rivalName),
      style: context.matchText.label.copyWith(
        fontSize: 14,
        color: NightMatchColors.rival,
      ),
    ),
  );
}
