import 'package:the_game/core/json/entity_ref_reader.dart';
import 'package:the_game/core/json/json_object_reader.dart';
import 'package:the_game/features/battles/engine/data/parsers/battle_event_header.dart';
import 'package:the_game/features/battles/engine/domain/events/game_round_event.dart';
import 'package:the_game/features/battles/games/grid/domain/events/grid_events.dart';
import 'package:the_game/features/battles/games/grid/domain/models/grid_round.dart';

GameRoundStarted parseGridRoundStart(
  BattleEventHeader header,
  JsonObjectReader data,
) {
  return GridRoundStarted(
    serverTime: header.serverTime,
    battleId: header.battleId,
    seq: header.seq,
    roundNo: data.readInt('roundNo'),
    rows: readGridCriteria(data.readObjectList('rows')),
    cols: readGridCriteria(data.readObjectList('cols')),
    firstTurnParticipantId: data.readString('firstTurnParticipantId'),
  );
}

GameRoundEvent parseGridEvent(
  String eventName,
  BattleEventHeader header,
  JsonObjectReader data,
) {
  switch (eventName) {
    case 'grid:turn':
      return GridTurnStarted(
        serverTime: header.serverTime,
        battleId: header.battleId,
        seq: header.seq,
        roundNo: data.readInt('roundNo'),
        participantId: data.readString('participantId'),
        turnDeadlineAt: data.readTimestamp('turnDeadlineAt'),
        attemptsLeft: data.readInt('attemptsLeft'),
      );
    case 'grid:claimed':
      return GridCellClaimed(
        serverTime: header.serverTime,
        battleId: header.battleId,
        seq: header.seq,
        roundNo: data.readInt('roundNo'),
        cell: _readCell(data.readObject('cell')),
        participantId: data.readString('participantId'),
        player: readEntityRef(data.readObject('player')),
      );
    case 'grid:missed':
      final cell = data.readOptionalObject('cell');
      final answer = data.readOptionalObject('answer');
      return GridTurnMissed(
        serverTime: header.serverTime,
        battleId: header.battleId,
        seq: header.seq,
        roundNo: data.readInt('roundNo'),
        cell: cell == null ? null : _readCell(cell),
        participantId: data.readString('participantId'),
        answer: answer == null ? null : readEntityRef(answer),
        hasTimedOut: data.readBool('timedOut'),
        wasSkipped: data.readBool('skipped'),
      );
  }
  throw FormatException('$eventName is not a GRID event');
}

List<GridCriterion> readGridCriteria(List<JsonObjectReader> criteria) => [
  for (final criterion in criteria)
    GridCriterion(
      kind: switch (criterion.readString('kind')) {
        'CLUB' => GridCriterionKind.club,
        'NATIONALITY' => GridCriterionKind.nationality,
        'COMPETITION_WON' => GridCriterionKind.competitionWon,
        _ => GridCriterionKind.unknown,
      },
      entity: readEntityRef(criterion.readObject('entity')),
    ),
];

GridCell readGridCell(JsonObjectReader cell) => _readCell(cell);

GridCell _readCell(JsonObjectReader cell) =>
    GridCell(row: cell.readInt('row'), col: cell.readInt('col'));
