import 'package:the_game/core/json/entity_ref_reader.dart';
import 'package:the_game/core/json/json_object_reader.dart';
import 'package:the_game/features/battles/engine/domain/models/current_round.dart';
import 'package:the_game/features/battles/engine/domain/models/round_context.dart';
import 'package:the_game/features/battles/games/auction/data/parsers/auction_parser.dart';
import 'package:the_game/features/battles/games/auction/domain/models/auction_round.dart';

AuctionRound readAuctionSnapshotRound(
  JsonObjectReader round,
  CurrentRound? previous,
  RoundContext context,
) {
  final deadlines = round.readOptionalObject('deadlines');
  final deadline = deadlines == null || deadlines.json.isEmpty
      ? null
      : deadlines.readTimestamp(deadlines.json.keys.first);
  return AuctionRound(
    roundNo: round.readInt('roundNo'),
    lists: readAuctionListOffers(round.readObjectList('lists')),
    phase: switch (round.readOptionalString('phase')) {
      'BIDDING' => AuctionPhase.bidding,
      'PROVING' => AuctionPhase.proving,
      'STEALING' => AuctionPhase.stealing,
      'CLOSED' => AuctionPhase.closed,
      _ => AuctionPhase.picking,
    },
    pickerParticipantId: round.readOptionalString('picker') ?? '',
    pickedList: round.readOptionalInt('pickedList'),
    bids: [
      if (round.json.containsKey('bids'))
        for (final bid in round.readObjectList('bids'))
          AuctionBid(
            participantId: bid.readString('participantId'),
            amount: bid.readInt('amount'),
          ),
    ],
    turnParticipantId: round.readOptionalString('turnOf'),
    deadline: deadline,
    proverParticipantId: round.readOptionalString('prover'),
    amount: round.readOptionalInt('amount'),
    isAllIn: round.readOptionalBool('allIn') ?? false,
    maxWrong: round.readOptionalInt('maxWrong'),
    saidNames: [
      if (round.json.containsKey('found'))
        for (final said in round.readObjectList('found'))
          AuctionSaidName(
            player: readEntityRef(said.readObject('player')),
            participantId: said.readString('saidBy'),
          ),
    ],
    strikes: round.readOptionalInt('strikes') ?? 0,
    stealerParticipantId: round.readOptionalString('stealer'),
  );
}
