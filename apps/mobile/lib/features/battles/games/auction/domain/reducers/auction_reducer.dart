import 'package:the_game/features/battles/engine/domain/models/current_round.dart';
import 'package:the_game/features/battles/engine/domain/models/round_context.dart';
import 'package:the_game/features/battles/games/auction/domain/events/auction_events.dart';
import 'package:the_game/features/battles/games/auction/domain/models/auction_round.dart';

/// The `AUCTION` round after [event] (`08 §11`): pure, from server events only.
CurrentRound? applyAuctionEvent(
  CurrentRound? round,
  AuctionEvent event,
  RoundContext context,
) {
  switch (event) {
    case AuctionRoundStarted():
      return AuctionRound(
        roundNo: event.roundNo,
        lists: event.lists,
        phase: AuctionPhase.picking,
        pickerParticipantId: event.pickerParticipantId,
        deadline: event.pickDeadlineAt,
      );
    case AuctionListPicked() when round is AuctionRound:
      return round.copyWith(
        phase: AuctionPhase.bidding,
        pickedList: event.list,
      );
    case AuctionTurnStarted() when round is AuctionRound:
      return round.copyWith(
        phase: AuctionPhase.bidding,
        turnParticipantId: event.participantId,
        deadline: event.turnDeadlineAt,
        currentBidderId: event.currentBidderId,
      );
    case AuctionBidPlaced() when round is AuctionRound:
      return round.copyWith(
        bids: [
          ...round.bids,
          AuctionBid(participantId: event.participantId, amount: event.amount),
        ],
        currentBidderId: event.participantId,
      );
    case AuctionProofStarted() when round is AuctionRound:
      return round.copyWith(
        phase: AuctionPhase.proving,
        proverParticipantId: event.proverParticipantId,
        amount: event.amount,
        isAllIn: event.reason == AuctionProofReason.allIn,
        maxWrong: event.maxWrong,
        deadline: event.proofDeadlineAt,
      );
    case AuctionAnswered() when round is AuctionRound:
      final player = event.player;
      return round.copyWith(
        saidNames:
            event.outcome == AuctionAnswerOutcome.correct && player != null
            ? [
                ...round.saidNames,
                AuctionSaidName(
                  player: player,
                  participantId: event.participantId,
                ),
              ]
            : null,
        strikes: event.strikes,
        lastAnswer: event,
        feed: [...round.feed, event],
      );
    case AuctionStealStarted() when round is AuctionRound:
      return round.copyWith(
        phase: AuctionPhase.stealing,
        stealerParticipantId: event.stealerParticipantId,
        deadline: event.stealDeadlineAt,
        stealNames: event.names,
      );
    default:
      return round;
  }
}
