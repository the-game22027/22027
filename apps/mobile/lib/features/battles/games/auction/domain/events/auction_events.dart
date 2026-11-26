import 'package:the_game/core/models/entity_ref.dart';
import 'package:the_game/features/battles/engine/domain/events/game_round_event.dart';
import 'package:the_game/features/battles/engine/domain/models/current_round.dart';
import 'package:the_game/features/battles/engine/domain/models/round_context.dart';
import 'package:the_game/features/battles/games/auction/domain/models/auction_round.dart';
import 'package:the_game/features/battles/games/auction/domain/reducers/auction_reducer.dart';

/// Every `AUCTION` event; each applies itself through [applyAuctionEvent].
sealed class AuctionEvent extends GameRoundEvent {
  const AuctionEvent({required super.serverTime, super.battleId, super.seq});

  @override
  CurrentRound? applyTo(CurrentRound? round, RoundContext context) =>
      applyAuctionEvent(round, this, context);
}

/// `round:start` of an `AUCTION` round: three lists to pick from (`08` §11.1).
class AuctionRoundStarted extends AuctionEvent
    implements GameRoundStartedWithFirstMover {
  const AuctionRoundStarted({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.lists,
    required this.pickerParticipantId,
    required this.pickDeadlineAt,
  });

  final int roundNo;
  final List<AuctionListOffer> lists;
  final String pickerParticipantId;
  final DateTime pickDeadlineAt;

  @override
  String get firstMoverParticipantId => pickerParticipantId;
}

/// `auction:picked`: the list this round plays.
class AuctionListPicked extends AuctionEvent {
  const AuctionListPicked({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.list,
    required this.title,
    required this.answerCount,
    required this.wasPickedByServer,
  });

  final int roundNo;

  /// 0, 1 or 2: the index in [AuctionRoundStarted.lists].
  final int list;
  final String title;
  final int answerCount;

  /// The picker ran out of time, so the server picked (`auto`).
  final bool wasPickedByServer;
}

/// `auction:turn`: whose bidding turn it is.
class AuctionTurnStarted extends AuctionEvent {
  const AuctionTurnStarted({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.participantId,
    required this.turnDeadlineAt,
    this.currentBid,
    this.currentBidderId,
  });

  final int roundNo;
  final String participantId;
  final DateTime turnDeadlineAt;

  /// `null` before the opening bid.
  final int? currentBid;
  final String? currentBidderId;
}

/// `auction:bid`.
class AuctionBidPlaced extends AuctionEvent {
  const AuctionBidPlaced({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.participantId,
    required this.amount,
    required this.isAllIn,
  });

  final int roundNo;
  final String participantId;
  final int amount;

  /// A bid of the whole list ("كله يا عم"): the proof starts at once.
  final bool isAllIn;
}

/// `auction:proof`: the last bidder must now type that many names.
class AuctionProofStarted extends AuctionEvent {
  const AuctionProofStarted({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.proverParticipantId,
    required this.amount,
    required this.maxWrong,
    required this.proofDeadlineAt,
    required this.reason,
  });

  final int roundNo;
  final String proverParticipantId;
  final int amount;

  /// Wrong or repeated names allowed before a bust.
  final int maxWrong;
  final DateTime proofDeadlineAt;
  final AuctionProofReason reason;
}

/// `auction:answered`: a judged name during the proof or the steal.
class AuctionAnswered extends AuctionEvent {
  const AuctionAnswered({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.participantId,
    required this.phase,
    required this.outcome,
    required this.found,
    required this.strikes,
    this.player,
  });

  final int roundNo;
  final String participantId;
  final AuctionAnswerPhase phase;
  final AuctionAnswerOutcome outcome;

  /// Missing for a wrong name when wrong answers are hidden.
  final EntityRef? player;

  /// Right names so far in this phase (the proof, or the steal).
  final int found;
  final int strikes;
}

/// `auction:steal`: the prover busted; the other player may steal the round.
class AuctionStealStarted extends AuctionEvent {
  const AuctionStealStarted({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.stealerParticipantId,
    required this.names,
    required this.stealDeadlineAt,
  });

  final int roundNo;
  final String stealerParticipantId;

  /// How many unsaid names the steal needs (DEC-76: 1).
  final int names;
  final DateTime stealDeadlineAt;
}
