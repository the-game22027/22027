import 'package:the_game/core/json/entity_ref_reader.dart';
import 'package:the_game/core/json/json_object_reader.dart';
import 'package:the_game/features/battles/engine/domain/models/current_round.dart';
import 'package:the_game/features/battles/engine/domain/models/round_context.dart';
import 'package:the_game/features/battles/games/siege/data/parsers/siege_readers.dart';
import 'package:the_game/features/battles/games/siege/domain/models/siege_round.dart';

SiegeRound readSiegeSnapshotRound(
  JsonObjectReader round,
  CurrentRound? previous,
  RoundContext context,
) {
  final roundNo = round.readInt('roundNo');
  final board = readSiegeBoard(round.readObject('board'));
  final prior = previous is SiegeRound && previous.roundNo == roundNo
      ? previous
      : null;
  final phaseRaw = round.readOptionalString('phase');
  final phase = phaseRaw == 'CLOSED' ? SiegePhase.closed : SiegePhase.playing;
  final totalCells = board.size * board.size;
  final closedBy = round.json.containsKey('closedBy')
      ? readSiegeClosedBy(round, 'closedBy')
      : List<String?>.filled(totalCells, siegeCellOpen);
  final positionsObj = round.readOptionalObject('positions');
  final positions = positionsObj == null
      ? (prior?.positions ?? const {})
      : readSiegePositions(positionsObj);
  final pathsObj = round.readOptionalObject('paths');
  final paths = pathsObj == null
      ? (prior?.paths ?? const {})
      : readSiegePaths(pathsObj);
  final turnOf = round.readOptionalString('turnOf') ?? prior?.turnParticipantId;
  return SiegeRound(
    roundNo: roundNo,
    board: board,
    firstMoverId: prior?.firstMoverId ?? turnOf ?? '',
    phase: phase,
    closedBy: closedBy,
    positions: positions,
    paths: paths,
    usedNames: round.json.containsKey('usedNames')
        ? [
            for (final ref in round.readObjectList('usedNames'))
              readEntityRef(ref),
          ]
        : (prior?.usedNames ?? const []),
    turnParticipantId: turnOf,
    turnNo: round.readOptionalInt('turnNo') ?? prior?.turnNo ?? 0,
    turnDeadlineAt:
        round.readOptionalTimestamp('turnDeadlineAt') ?? prior?.turnDeadlineAt,
    reachable: round.json.containsKey('reachable')
        ? readSiegeCoordList(round.readObjectList('reachable'))
        : const [],
    lastMove: prior?.lastMove,
    lastMiss: prior?.lastMiss,
  );
}
