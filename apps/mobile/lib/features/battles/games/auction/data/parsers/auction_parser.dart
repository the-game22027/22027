import 'package:the_game/core/json/entity_ref_reader.dart';
import 'package:the_game/core/json/json_object_reader.dart';
import 'package:the_game/features/battles/engine/data/parsers/battle_event_header.dart';
import 'package:the_game/features/battles/engine/domain/events/game_round_event.dart';
import 'package:the_game/features/battles/games/auction/domain/events/auction_events.dart';
import 'package:the_game/features/battles/games/auction/domain/models/auction_round.dart';

GameRoundStarted parseAuctionRoundStart(
  BattleEventHeader header,
  JsonObjectReader data,
) {
  return AuctionRoundStarted(
    serverTime: header.serverTime,
    battleId: header.battleId,
    seq: header.seq,
    roundNo: data.readInt('roundNo'),
    lists: readAuctionListOffers(data.readObjectList('lists')),
    pickerParticipantId: data.readString('pickerParticipantId'),
    pickDeadlineAt: data.readTimestamp('pickDeadlineAt'),
  );
}

GameRoundEvent parseAuctionEvent(
  String eventName,
  BattleEventHeader header,
  JsonObjectReader data,
) {
  switch (eventName) {
    case 'auction:picked':
      return AuctionListPicked(
        serverTime: header.serverTime,
        battleId: header.battleId,
        seq: header.seq,
        roundNo: data.readInt('roundNo'),
        list: data.readInt('list'),
        title: data.readString('title'),
        answerCount: data.readInt('answerCount'),
        wasPickedByServer: data.readBool('auto'),
      );
    case 'auction:turn':
      return AuctionTurnStarted(
        serverTime: header.serverTime,
        battleId: header.battleId,
        seq: header.seq,
        roundNo: data.readInt('roundNo'),
        participantId: data.readString('participantId'),
        turnDeadlineAt: data.readTimestamp('turnDeadlineAt'),
        currentBid: data.readOptionalInt('currentBid'),
        currentBidderId: data.readOptionalString('currentBidderId'),
      );
    case 'auction:bid':
      return AuctionBidPlaced(
        serverTime: header.serverTime,
        battleId: header.battleId,
        seq: header.seq,
        roundNo: data.readInt('roundNo'),
        participantId: data.readString('participantId'),
        amount: data.readInt('amount'),
        isAllIn: data.readBool('allIn'),
      );
    case 'auction:proof':
      return AuctionProofStarted(
        serverTime: header.serverTime,
        battleId: header.battleId,
        seq: header.seq,
        roundNo: data.readInt('roundNo'),
        proverParticipantId: data.readString('proverParticipantId'),
        amount: data.readInt('amount'),
        maxWrong: data.readInt('maxWrong'),
        proofDeadlineAt: data.readTimestamp('proofDeadlineAt'),
        reason: switch (data.readString('reason')) {
          'CALL' => AuctionProofReason.call,
          'ALL_IN' => AuctionProofReason.allIn,
          'TIMEOUT' => AuctionProofReason.timeout,
          _ => AuctionProofReason.unknown,
        },
      );
    case 'auction:answered':
      final answeredPlayer = data.readOptionalObject('player');
      return AuctionAnswered(
        serverTime: header.serverTime,
        battleId: header.battleId,
        seq: header.seq,
        roundNo: data.readInt('roundNo'),
        participantId: data.readString('participantId'),
        phase: switch (data.readString('phase')) {
          'PROOF' => AuctionAnswerPhase.proof,
          'STEAL' => AuctionAnswerPhase.steal,
          _ => AuctionAnswerPhase.unknown,
        },
        outcome: switch (data.readString('outcome')) {
          'CORRECT' => AuctionAnswerOutcome.correct,
          'WRONG' => AuctionAnswerOutcome.wrong,
          'REPEATED' => AuctionAnswerOutcome.repeated,
          _ => AuctionAnswerOutcome.unknown,
        },
        player: answeredPlayer == null ? null : readEntityRef(answeredPlayer),
        found: data.readInt('found'),
        strikes: data.readInt('strikes'),
      );
    case 'auction:steal':
      return AuctionStealStarted(
        serverTime: header.serverTime,
        battleId: header.battleId,
        seq: header.seq,
        roundNo: data.readInt('roundNo'),
        stealerParticipantId: data.readString('stealerParticipantId'),
        names: data.readInt('names'),
        stealDeadlineAt: data.readTimestamp('stealDeadlineAt'),
      );
  }
  throw FormatException('$eventName is not a AUCTION event');
}

List<AuctionListOffer> readAuctionListOffers(List<JsonObjectReader> lists) => [
  for (final list in lists)
    AuctionListOffer(
      title: list.readString('title'),
      answerCount: list.readInt('answerCount'),
    ),
];
