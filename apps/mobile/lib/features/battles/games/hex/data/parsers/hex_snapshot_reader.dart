import 'package:the_game/core/json/json_object_reader.dart';
import 'package:the_game/features/battles/engine/domain/models/current_round.dart';
import 'package:the_game/features/battles/engine/domain/models/round_context.dart';
import 'package:the_game/features/battles/games/hex/data/parsers/hex_parser.dart';
import 'package:the_game/features/battles/games/hex/domain/models/hex_round.dart';

HexRound readHexSnapshotRound(
  JsonObjectReader round,
  CurrentRound? previous,
  RoundContext context,
) {
  final lockouts = round.readOptionalObject('lockedUntil');
  final clears = round.readOptionalObject('clearsLeft');
  final sides = round.readOptionalObject('sides');
  final board = round.readStringList('board');
  final owners = round.json['owners'];
  return HexRound(
    roundNo: round.readInt('roundNo'),
    size: round.readInt('size'),
    board: board,
    owners: owners is List
        ? [for (final owner in owners) owner is String ? owner : null]
        : List<String?>.filled(board.length, null),
    sides: sides == null ? const {} : readHexSides(sides),
    phase: switch (round.readOptionalString('phase')) {
      'RACING' => HexPhase.racing,
      'CLOSED' => HexPhase.closed,
      _ => HexPhase.picking,
    },
    turnParticipantId: round.readOptionalString('turnOf') ?? '',
    deadline: round.readTimestamp('deadline'),
    clearsLeft: clears == null ? const {} : readIntMap(clears),
    racingCell: round.readOptionalInt('racingCell'),
    question: round.readOptionalString('question'),
    letter: round.readOptionalString('letter'),
    picks: round.readOptionalInt('picks') ?? 0,
    lockedUntil: {
      if (lockouts != null)
        for (final participantId in lockouts.json.keys)
          participantId.toString(): ?lockouts.readOptionalTimestamp(
            participantId.toString(),
          ),
    },
  );
}
