import 'package:the_game/core/json/entity_ref_reader.dart';
import 'package:the_game/core/json/json_object_reader.dart';
import 'package:the_game/core/models/entity_ref.dart';
import 'package:the_game/features/battles/engine/domain/events/battle_flow_events.dart';

/// How a round ended (`08` §11.3): proved, stolen, or a bust nobody won.
enum AuctionRoundEnd { proved, stolen, bust }

/// One name of the list at the end of the round, and who said it (null: nobody did).
class AuctionRevealName {
  const AuctionRevealName({required this.player, this.saidBy});

  final EntityRef player;
  final String? saidBy;
}

/// The reveal of an `AUCTION` round: the whole list, marked with who said each name.
class AuctionReveal {
  const AuctionReveal({
    required this.roundNo,
    required this.questionId,
    required this.listIndex,
    required this.end,
    required this.bid,
    required this.names,
    required this.winnerIds,
  });

  final int roundNo;
  final String questionId;
  final int listIndex;
  final AuctionRoundEnd end;
  final int? bid;
  final List<AuctionRevealName> names;
  final List<String> winnerIds;

  int countSaidBy(String participantId) =>
      names.where((name) => name.saidBy == participantId).length;
}

/// Reads the reveal of an `AUCTION` round, or null for another game's reveal.
AuctionReveal? tryReadAuctionReveal(RoundEnded ended) {
  final json = ended.reveal;
  if (!json.containsKey('answers') || !json.containsKey('outcome')) return null;
  final reveal = JsonObjectReader(json, 'auction reveal');
  return AuctionReveal(
    roundNo: ended.roundNo,
    questionId: ended.questionId,
    listIndex: reveal.readOptionalInt('list') ?? 0,
    end: switch (reveal.readString('outcome')) {
      'PROVED' => AuctionRoundEnd.proved,
      'STOLEN' => AuctionRoundEnd.stolen,
      _ => AuctionRoundEnd.bust,
    },
    bid: reveal.readOptionalInt('bid'),
    names: [
      for (final answer in reveal.readObjectList('answers'))
        AuctionRevealName(
          player: readEntityRef(answer.readObject('player')),
          saidBy: answer.readOptionalString('saidBy'),
        ),
    ],
    winnerIds: ended.winnerParticipantIds,
  );
}
