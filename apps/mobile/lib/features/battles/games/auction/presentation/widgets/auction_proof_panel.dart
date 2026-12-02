import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/features/battles/games/auction/domain/models/auction_round.dart';
import 'package:the_game/features/battles/games/auction/presentation/widgets/auction_proof_feed.dart';
import 'package:the_game/features/battles/games/auction/presentation/widgets/auction_proof_header.dart';
import 'package:the_game/features/battles/games/auction/presentation/widgets/auction_settings.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The proof, whoever proves: the card, the banner for the last wrong answer (or the all-in's
/// own), and every answer live. The answer bar or the rival's card go below, in the live view.
class AuctionProofPanel extends StatelessWidget {
  const AuctionProofPanel({
    required this.round,
    required this.youId,
    required this.rivalName,
    required this.settings,
    required this.secondsLeft,
    super.key,
  });

  final AuctionRound round;
  final String youId;
  final String rivalName;
  final AuctionSettings settings;
  final int secondsLeft;

  AuctionProofBanner? _buildBanner(AppLocalizations l10n) {
    final last = round.lastAnswer;
    final maxWrong = round.maxWrong ?? 0;
    if (last != null &&
        last.phase == AuctionAnswerPhase.proof &&
        last.outcome != AuctionAnswerOutcome.correct) {
      final name = last.player?.name;
      final isMine = last.participantId == youId;
      final title = !isMine
          ? name == null
                ? l10n.auctionBannerWrongUnnamed(last.strikes, maxWrong)
                : l10n.auctionBannerRivalWrong(
                    rivalName,
                    name,
                    last.strikes,
                    maxWrong,
                  )
          : name == null
          ? l10n.auctionBannerWrongUnnamed(last.strikes, maxWrong)
          : last.outcome == AuctionAnswerOutcome.repeated
          ? l10n.auctionBannerRepeated(name, last.strikes, maxWrong)
          : l10n.auctionBannerWrong(name, last.strikes, maxWrong);
      return AuctionProofBanner(
        title: title,
        body: !isMine && last.strikes == maxWrong - 1
            ? l10n.auctionBannerRivalLastStrike(
                rivalName,
                settings.stealSeconds,
              )
            : null,
        isGold: false,
      );
    }
    return round.isAllIn
        ? AuctionProofBanner(
            title: l10n.auctionBannerAllInTitle(settings.allInPoints),
            body: l10n.auctionBannerAllInBody,
            isGold: true,
          )
        : null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final maxWrong = round.maxWrong ?? 0;
    final banner = _buildBanner(l10n);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AuctionProofHeader(
          isMine: round.proverParticipantId == youId,
          isAllIn: round.isAllIn,
          rivalName: rivalName,
          title: round.lists[round.pickedList ?? 0].title,
          found: round.saidNames.length,
          bid: round.amount ?? 0,
          strikes: round.strikes,
          maxWrong: maxWrong,
          secondsLeft: secondsLeft,
          allInPoints: settings.allInPoints,
        ),
        if (banner != null) ...[
          const SizedBox(height: MatchSpacing.small),
          banner,
        ],
        const SizedBox(height: MatchSpacing.small),
        AuctionProofFeed(
          answers: round.feed,
          hint: round.isAllIn
              ? l10n.auctionStrikeOnlyOne
              : l10n.auctionStrikesAllowed(maxWrong),
        ),
      ],
    );
  }
}
