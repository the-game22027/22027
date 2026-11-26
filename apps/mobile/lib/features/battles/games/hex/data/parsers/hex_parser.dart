import 'package:the_game/core/json/entity_ref_reader.dart';
import 'package:the_game/core/json/json_object_reader.dart';
import 'package:the_game/features/battles/engine/data/parsers/battle_event_header.dart';
import 'package:the_game/features/battles/engine/domain/events/game_round_event.dart';
import 'package:the_game/features/battles/games/hex/domain/events/hex_events.dart';
import 'package:the_game/features/battles/games/hex/domain/models/hex_round.dart';

GameRoundStarted parseHexRoundStart(
  BattleEventHeader header,
  JsonObjectReader data,
) {
  return HexRoundStarted(
    serverTime: header.serverTime,
    battleId: header.battleId,
    seq: header.seq,
    roundNo: data.readInt('roundNo'),
    size: data.readInt('size'),
    board: data.readStringList('board'),
    sides: readHexSides(data.readObject('sides')),
    firstPickerParticipantId: data.readString('firstPickerParticipantId'),
    pickDeadlineAt: data.readTimestamp('pickDeadlineAt'),
    clearsLeft: readIntMap(data.readObject('clearsLeft')),
  );
}

GameRoundEvent parseHexEvent(
  String eventName,
  BattleEventHeader header,
  JsonObjectReader data,
) {
  switch (eventName) {
    case 'hex:turn':
      return HexTurnStarted(
        serverTime: header.serverTime,
        battleId: header.battleId,
        seq: header.seq,
        roundNo: data.readInt('roundNo'),
        participantId: data.readString('participantId'),
        pickDeadlineAt: data.readTimestamp('pickDeadlineAt'),
      );
    case 'hex:race':
      return HexRaceStarted(
        serverTime: header.serverTime,
        battleId: header.battleId,
        seq: header.seq,
        roundNo: data.readInt('roundNo'),
        cell: data.readInt('cell'),
        pickedBy: data.readString('pickedBy'),
        wasPickedByServer: data.readBool('auto'),
        wasCleared: data.readBool('cleared'),
        question: data.readString('question'),
        letter: data.readString('letter'),
        answerDeadlineAt: data.readTimestamp('answerDeadlineAt'),
      );
    case 'hex:answered':
      final wrongPlayer = data.readOptionalObject('player');
      return HexWrongAnswer(
        serverTime: header.serverTime,
        battleId: header.battleId,
        seq: header.seq,
        roundNo: data.readInt('roundNo'),
        participantId: data.readString('participantId'),
        lockedUntil: data.readTimestamp('lockedUntil'),
        player: wrongPlayer == null ? null : readEntityRef(wrongPlayer),
      );
    case 'hex:claimed':
      return HexCellClaimed(
        serverTime: header.serverTime,
        battleId: header.battleId,
        seq: header.seq,
        roundNo: data.readInt('roundNo'),
        cell: data.readInt('cell'),
        participantId: data.readString('participantId'),
        player: readEntityRef(data.readObject('player')),
        rightNames: [
          for (final name in data.readObjectList('rightNames'))
            readEntityRef(name),
        ],
      );
    case 'hex:expired':
      return HexRaceExpired(
        serverTime: header.serverTime,
        battleId: header.battleId,
        seq: header.seq,
        roundNo: data.readInt('roundNo'),
        cell: data.readInt('cell'),
        rightNames: [
          for (final name in data.readObjectList('rightNames'))
            readEntityRef(name),
        ],
      );
  }
  throw FormatException('$eventName is not a HEX event');
}

Map<String, HexSide> readHexSides(JsonObjectReader sides) => {
  for (final participantId in sides.json.keys)
    participantId.toString(): findHexSideByCode(
      sides.readString(participantId.toString()),
    ),
};
