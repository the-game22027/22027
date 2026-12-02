import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/pill.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/games/auction/domain/models/auction_round.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The picked list on a small card (`AuctionBid`, above the board): its title and size.
class AuctionListCard extends StatelessWidget {
  const AuctionListCard({required this.list, super.key});

  final AuctionListOffer list;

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
        borderRadius: BorderRadius.circular(MatchRadius.medium + 2),
        border: Border.all(color: NightMatchColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.auctionListOfRound,
                  style: context.matchText.caption.copyWith(fontSize: 12),
                ),
              ),
              Pill(
                label: l10n.auctionNamesInList(list.answerCount),
                color: NightMatchColors.accent,
                background: NightMatchColors.raisedHigh,
                compact: true,
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            list.title,
            style: context.matchText.label.copyWith(fontSize: 15, height: 1.45),
          ),
        ],
      ),
    );
  }
}
