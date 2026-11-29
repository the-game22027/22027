import 'package:the_game/core/json/entity_ref_reader.dart';
import 'package:the_game/core/json/json_object_reader.dart';
import 'package:the_game/features/battles/engine/domain/models/current_round.dart';
import 'package:the_game/features/battles/engine/domain/models/round_context.dart';
import 'package:the_game/features/battles/games/bridge/data/parsers/bridge_parser.dart';
import 'package:the_game/features/battles/games/bridge/domain/models/bridge_round.dart';

/// The server sends the board before the first turn, then the lines, squares, turn and phase.
BridgeRound readBridgeSnapshotRound(
  JsonObjectReader round,
  CurrentRound? previous,
  RoundContext context,
) {
  final size = round.readInt('size');
  final hasStarted = round.json.containsKey('lines');
  final lines = hasStarted
      ? round.readObjectList('lines')
      : const <JsonObjectReader>[];
  return BridgeRound(
    roundNo: round.readInt('roundNo'),
    size: size,
    clubs: [
      for (final club in round.readObjectList('clubs')) readEntityRef(club),
    ],
    lines: readBridgeLines(lines),
    goalsSince: round.readString('goalsSince'),
    turnId: round.readOptionalString('turnId') ?? '',
    phase: switch (round.readOptionalString('phase')) {
      'ANSWERING' => BridgePhase.answering,
      'CLOSED' => BridgePhase.closed,
      _ => BridgePhase.picking,
    },
    squares: hasStarted
        ? [
            for (final owner in round.json['squares'] as List<Object?>)
              owner as String?,
          ]
        : List.filled((size - 1) * (size - 1), null),
    drawn: {
      for (final line in lines)
        if (line.readOptionalString('drawnBy') case final drawnBy?)
          line.readInt('line'): BridgeDrawnLine(
            drawnBy: drawnBy,
            isRight: line.readOptionalBool('right') ?? false,
            scorer: switch (line.readOptionalObject('scorer')) {
              final scorer? => readEntityRef(scorer),
              null => null,
            },
            evidence: line.json.containsKey('evidence')
                ? line.readStringList('evidence')
                : const [],
          ),
    },
    line: round.readOptionalInt('line'),
    deadline: round.readOptionalTimestamp('deadline'),
    points: hasStarted ? readIntMap(round.readObject('points')) : const {},
  );
}
