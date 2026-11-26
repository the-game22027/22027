import 'package:the_game/core/json/json_object_reader.dart';
import 'package:the_game/features/battles/engine/domain/models/current_round.dart';
import 'package:the_game/features/battles/engine/domain/models/round_context.dart';
import 'package:the_game/features/battles/games/grid/data/parsers/grid_parser.dart';
import 'package:the_game/features/battles/games/grid/domain/models/grid_round.dart';

GridRound readGridSnapshotRound(
  JsonObjectReader round,
  CurrentRound? previous,
  RoundContext context,
) {
  final roundNo = round.readInt('roundNo');
  final grid = GridRound(
    roundNo: roundNo,
    rows: readGridCriteria(round.readObjectList('rows')),
    cols: readGridCriteria(round.readObjectList('cols')),
  );
  if (!round.json.containsKey('board')) return grid;
  final deadlines = round.readOptionalObject('deadlines');
  return GridRound(
    roundNo: roundNo,
    rows: grid.rows,
    cols: grid.cols,
    cellOwners: {
      for (final cell in round.readObjectList('board'))
        readGridCell(cell.readObject('cell')): ?cell.readOptionalString(
          'owner',
        ),
    },
    turnParticipantId: round.readOptionalString('turnOf'),
    turnDeadlineAt: deadlines?.readOptionalTimestamp('turnDeadlineAt'),
    attemptsLeft: round.readOptionalInt('attemptsLeft'),
  );
}
