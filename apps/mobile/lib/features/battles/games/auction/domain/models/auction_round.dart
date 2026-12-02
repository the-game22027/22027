import 'package:the_game/core/models/entity_ref.dart';
import 'package:the_game/features/battles/engine/domain/models/current_round.dart';
import 'package:the_game/features/battles/games/auction/domain/events/auction_events.dart';

/// One AUCTION list offered at the start of a round (`08` §11): its title in the viewer's language.
class AuctionListOffer {
  const AuctionListOffer({required this.title, required this.answerCount});

  final String title;

  /// How many names the list has (DEC-76: shown).
  final int answerCount;
}

enum AuctionAnswerPhase { proof, steal, unknown }

enum AuctionAnswerOutcome { correct, wrong, repeated, unknown }

enum AuctionProofReason { call, allIn, timeout, unknown }

enum AuctionPhase { picking, bidding, proving, stealing, closed }

/// A bid in an AUCTION round.
class AuctionBid {
  const AuctionBid({required this.participantId, required this.amount});

  final String participantId;
  final int amount;
}

/// A right name said in an AUCTION round, and who said it.
class AuctionSaidName {
  const AuctionSaidName({required this.player, required this.participantId});

  final EntityRef player;
  final String participantId;
}

/// An `AUCTION` round (`08` §11): pick a list, bid, prove it live, maybe a steal.
class AuctionRound extends CurrentRound {
  const AuctionRound({
    required int roundNo,
    required this.lists,
    required this.phase,
    required this.pickerParticipantId,
    this.pickedList,
    this.bids = const [],
    this.turnParticipantId,
    this.deadline,
    this.proverParticipantId,
    this.amount,
    this.isAllIn = false,
    this.maxWrong,
    this.saidNames = const [],
    this.strikes = 0,
    this.stealerParticipantId,
    this.lastAnswer,
    this.feed = const [],
    this.stealNames = 1,
    this.currentBidderId,
  }) : super(roundNo);

  final List<AuctionListOffer> lists;
  final AuctionPhase phase;
  final String pickerParticipantId;
  final int? pickedList;
  final List<AuctionBid> bids;
  final String? turnParticipantId;

  /// The current phase's deadline: pick, bidding turn, proof or steal.
  final DateTime? deadline;
  final String? proverParticipantId;
  final int? amount;
  final bool isAllIn;
  final int? maxWrong;
  final List<AuctionSaidName> saidNames;
  final int strikes;
  final String? stealerParticipantId;
  final AuctionAnswered? lastAnswer;

  /// Every answer of the proof and the steal, in order, wrong and repeated ones too.
  final List<AuctionAnswered> feed;

  /// How many unsaid names the steal needs (`auction:steal.names`).
  final int stealNames;

  /// Who holds the highest bid; from `auction:turn`, or the last `auction:bid`.
  final String? currentBidderId;

  int? get currentBid => bids.isEmpty ? null : bids.last.amount;

  AuctionRound copyWith({
    AuctionPhase? phase,
    int? pickedList,
    List<AuctionBid>? bids,
    String? turnParticipantId,
    DateTime? deadline,
    String? proverParticipantId,
    int? amount,
    bool? isAllIn,
    int? maxWrong,
    List<AuctionSaidName>? saidNames,
    int? strikes,
    String? stealerParticipantId,
    AuctionAnswered? lastAnswer,
    List<AuctionAnswered>? feed,
    int? stealNames,
    String? currentBidderId,
  }) => AuctionRound(
    roundNo: roundNo,
    lists: lists,
    phase: phase ?? this.phase,
    pickerParticipantId: pickerParticipantId,
    pickedList: pickedList ?? this.pickedList,
    bids: bids ?? this.bids,
    turnParticipantId: turnParticipantId ?? this.turnParticipantId,
    deadline: deadline ?? this.deadline,
    proverParticipantId: proverParticipantId ?? this.proverParticipantId,
    amount: amount ?? this.amount,
    isAllIn: isAllIn ?? this.isAllIn,
    maxWrong: maxWrong ?? this.maxWrong,
    saidNames: saidNames ?? this.saidNames,
    strikes: strikes ?? this.strikes,
    stealerParticipantId: stealerParticipantId ?? this.stealerParticipantId,
    lastAnswer: lastAnswer ?? this.lastAnswer,
    feed: feed ?? this.feed,
    stealNames: stealNames ?? this.stealNames,
    currentBidderId: currentBidderId ?? this.currentBidderId,
  );
}
