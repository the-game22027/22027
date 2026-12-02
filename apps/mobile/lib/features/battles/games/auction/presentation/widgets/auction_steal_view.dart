import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/games/auction/domain/models/auction_round.dart';
import 'package:the_game/features/battles/games/auction/presentation/widgets/auction_steal_cards.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The steal (`AuctionSteal`): the chance, and the names already said that cannot be repeated.
class AuctionStealView extends StatelessWidget {
  const AuctionStealView({
    required this.round,
    required this.youId,
    required this.rivalName,
    required this.secondsLeft,
    super.key,
  });

  final AuctionRound round;
  final String youId;
  final String rivalName;
  final int secondsLeft;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isMine = round.stealerParticipantId == youId;
    final found = round.saidNames.length;
    final bid = round.amount ?? 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AuctionStealCard(
          isMine: isMine,
          rivalName: rivalName,
          secondsLeft: secondsLeft,
          headline: isMine
              ? l10n.auctionStealHeadline(rivalName, found, bid)
              : l10n.auctionStealHeadlineMine(found, bid),
          note: !isMine
              ? l10n.auctionRivalStealingNote(found, bid, secondsLeft)
              : round.stealNames == 1
              ? l10n.auctionStealNoteOne
              : l10n.auctionStealNoteMany(round.stealNames),
        ),
        const SizedBox(height: MatchSpacing.small),
        AuctionSaidChips(
          title: round.lists[round.pickedList ?? 0].title,
          names: [
            for (final said in round.saidNames)
              (said.player.name, said.participantId == youId),
          ],
        ),
      ],
    );
  }
}

/// Under the proof while the rival proves (`AuctionRivalProve`): what is at stake for you.
class AuctionRivalProvingNote extends StatelessWidget {
  const AuctionRivalProvingNote({required this.rivalName, super.key});

  final String rivalName;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsetsDirectional.symmetric(
      horizontal: MatchSpacing.large,
      vertical: 14,
    ),
    decoration: BoxDecoration(
      color: NightMatchColors.card,
      borderRadius: BorderRadius.circular(MatchRadius.large),
      border: Border.all(color: NightMatchColors.rival.withValues(alpha: 0.40)),
    ),
    child: Text(
      AppLocalizations.of(context).auctionRivalProving(rivalName),
      style: context.matchText.label.copyWith(
        fontSize: 13.5,
        color: NightMatchColors.rival,
      ),
    ),
  );
}
