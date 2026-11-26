import 'package:the_game/core/json/entity_ref_reader.dart';
import 'package:the_game/core/json/json_object_reader.dart';
import 'package:the_game/features/battles/engine/data/parsers/battle_event_header.dart';
import 'package:the_game/features/battles/engine/domain/events/game_round_event.dart';
import 'package:the_game/features/battles/games/mines/domain/events/mines_events.dart';
import 'package:the_game/features/battles/games/mines/domain/models/mines_round.dart';

GameRoundStarted parseMinesRoundStart(
  BattleEventHeader header,
  JsonObjectReader data,
) {
  return MinesRoundStarted(
    serverTime: header.serverTime,
    battleId: header.battleId,
    seq: header.seq,
    roundNo: data.readInt('roundNo'),
    criteria: readMinesCriteria(data.readObjectList('criteria')),
    answerCount: data.readInt('answerCount'),
    minesPerPlayer: data.readInt('minesPerPlayer'),
    hearts: data.readInt('hearts'),
    buryDeadlineAt: data.readTimestamp('buryDeadlineAt'),
    firstTurnParticipantId: data.readString('firstTurnParticipantId'),
  );
}

GameRoundEvent parseMinesEvent(
  String eventName,
  BattleEventHeader header,
  JsonObjectReader data,
) {
  switch (eventName) {
    case 'mines:turn':
      return MinesTurnStarted(
        serverTime: header.serverTime,
        battleId: header.battleId,
        seq: header.seq,
        roundNo: data.readInt('roundNo'),
        participantId: data.readString('participantId'),
        turnNo: data.readInt('turnNo'),
        turnDeadlineAt: data.readTimestamp('turnDeadlineAt'),
        yourMines: data.json.containsKey('yourMines')
            ? readMines(data.readObjectList('yourMines'))
            : null,
      );
    case 'mines:answered':
      final player = data.readOptionalObject('player');
      return MinesAnswered(
        serverTime: header.serverTime,
        battleId: header.battleId,
        seq: header.seq,
        roundNo: data.readInt('roundNo'),
        participantId: data.readString('participantId'),
        outcome: findMinesAnswerOutcomeByCode(data.readString('outcome')),
        player: player == null ? null : readEntityRef(player),
        buriedByParticipantId: data.readOptionalString('buriedBy'),
        heartsByParticipant: readCountsByParticipant(
          data.readObjectList('hearts'),
          'hearts',
        ),
        answersLeft: data.readInt('answersLeft'),
        minesLeftByParticipant: readCountsByParticipant(
          data.readObjectList('minesLeft'),
          'minesLeft',
        ),
      );
    case 'mines:scanned':
      return MinesScanned(
        serverTime: header.serverTime,
        battleId: header.battleId,
        seq: header.seq,
        roundNo: data.readInt('roundNo'),
        participantId: data.readString('participantId'),
        turnDeadlineAt: data.readTimestamp('turnDeadlineAt'),
        result: switch (data.readOptionalString('result')) {
          'MINE' => MineScanResult.mine,
          'CLEAR' => MineScanResult.clear,
          _ => null,
        },
      );
  }
  throw FormatException('$eventName is not a MINES event');
}

List<MinesCriterion> readMinesCriteria(List<JsonObjectReader> criteria) => [
  for (final criterion in criteria)
    MinesCriterion(
      kind: switch (criterion.readString('kind')) {
        'CLUB' => MinesCriterionKind.club,
        'NATIONALITY' => MinesCriterionKind.nationality,
        'DECADE' => MinesCriterionKind.decade,
        _ => MinesCriterionKind.unknown,
      },
      entity: switch (criterion.readOptionalObject('entity')) {
        final entity? => readEntityRef(entity),
        null => null,
      },
      fromYear: criterion.readOptionalInt('fromYear'),
    ),
];

/// `[{ participantId, <field> }]` → participant id → count.
Map<String, int> readCountsByParticipant(
  List<JsonObjectReader> counts,
  String field,
) => {
  for (final count in counts)
    count.readString('participantId'): count.readInt(field),
};
