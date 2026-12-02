import 'package:the_game/features/battles/engine/domain/events/battle_flow_events.dart';

/// How a board ended (`08` §13.4): someone connected, `maxPicks` ran out, or a forfeit.
enum HexBoardEnd { connected, maxPicks, forfeit }

/// The reveal of a `HEX` board: how it ended, the winning path and every cell's owner.
class HexReveal {
  const HexReveal({
    required this.roundNo,
    required this.questionId,
    required this.end,
    required this.path,
    required this.owners,
    required this.winnerIds,
  });

  final int roundNo;
  final String questionId;
  final HexBoardEnd end;

  /// The connecting cells, from one side to the other; empty unless [end] is connected.
  final List<int> path;
  final List<String?> owners;
  final List<String> winnerIds;

  int countCellsOf(String participantId) =>
      owners.where((owner) => owner == participantId).length;
}

/// Reads the reveal of a `HEX` board, or null for another game's reveal.
HexReveal? tryReadHexReveal(RoundEnded ended) {
  final json = ended.reveal;
  final owners = json['owners'];
  final outcome = json['outcome'];
  if (owners is! List || outcome is! String) return null;
  final path = json['path'];
  return HexReveal(
    roundNo: ended.roundNo,
    questionId: ended.questionId,
    end: switch (outcome) {
      'CONNECTED' => HexBoardEnd.connected,
      'FORFEIT' => HexBoardEnd.forfeit,
      _ => HexBoardEnd.maxPicks,
    },
    path: path is List
        ? [for (final cell in path) (cell as num).toInt()]
        : const [],
    owners: [for (final owner in owners) owner is String ? owner : null],
    winnerIds: ended.winnerParticipantIds,
  );
}
