import 'package:the_game/core/json/entity_ref_reader.dart';
import 'package:the_game/core/json/json_object_reader.dart';
import 'package:the_game/features/battles/engine/data/parsers/battle_event_header.dart';
import 'package:the_game/features/battles/engine/domain/events/game_round_event.dart';
import 'package:the_game/features/battles/games/siege/data/parsers/siege_readers.dart';
import 'package:the_game/features/battles/games/siege/domain/events/siege_events.dart';

GameRoundStarted parseSiegeRoundStart(
  BattleEventHeader header,
  JsonObjectReader data,
) {
  return SiegeRoundStarted(
    serverTime: header.serverTime,
    battleId: header.battleId,
    seq: header.seq,
    roundNo: data.readInt('roundNo'),
    board: readSiegeBoard(data.readObject('board')),
    positions: readSiegePositions(data.readObject('positions')),
    firstMoverId: data.readString('firstMoverId'),
  );
}

GameRoundEvent parseSiegeEvent(
  String eventName,
  BattleEventHeader header,
  JsonObjectReader data,
) {
  switch (eventName) {
    case 'siege:turn':
      return SiegeTurnStarted(
        serverTime: header.serverTime,
        battleId: header.battleId,
        seq: header.seq,
        roundNo: data.readInt('roundNo'),
        turnNo: data.readInt('turnNo'),
        participantId: data.readString('participantId'),
        turnDeadlineAt: data.readTimestamp('turnDeadlineAt'),
        reachable: readSiegeCoordList(data.readObjectList('reachable')),
      );
    case 'siege:moved':
      return SiegeMoved(
        serverTime: header.serverTime,
        battleId: header.battleId,
        seq: header.seq,
        roundNo: data.readInt('roundNo'),
        turnNo: data.readInt('turnNo'),
        participantId: data.readString('participantId'),
        from: readSiegeCoord(data.readObject('from')),
        to: readSiegeCoord(data.readObject('to')),
        answer: readEntityRef(data.readObject('answer')),
      );
    case 'siege:missed':
      return SiegeMissed(
        serverTime: header.serverTime,
        battleId: header.battleId,
        seq: header.seq,
        roundNo: data.readInt('roundNo'),
        turnNo: data.readInt('turnNo'),
        participantId: data.readString('participantId'),
        cell: readSiegeCoord(data.readObject('cell')),
        reason: readSiegeMissReason(data.readString('reason')),
        text: data.readOptionalString('text'),
        usedName: data.readOptionalString('usedName'),
      );
  }
  throw FormatException('$eventName is not a SIEGE event');
}
