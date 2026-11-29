import 'package:the_game/core/json/entity_ref_reader.dart';
import 'package:the_game/core/json/json_object_reader.dart';
import 'package:the_game/features/battles/engine/data/parsers/battle_event_header.dart';
import 'package:the_game/features/battles/engine/domain/events/game_round_event.dart';
import 'package:the_game/features/battles/games/bridge/domain/events/bridge_events.dart';
import 'package:the_game/features/battles/games/bridge/domain/models/bridge_round.dart';

GameRoundStarted parseBridgeRoundStart(
  BattleEventHeader header,
  JsonObjectReader data,
) {
  return BridgeRoundStarted(
    serverTime: header.serverTime,
    battleId: header.battleId,
    seq: header.seq,
    roundNo: data.readInt('roundNo'),
    size: data.readInt('size'),
    clubs: [
      for (final club in data.readObjectList('clubs')) readEntityRef(club),
    ],
    lines: readBridgeLines(data.readObjectList('lines')),
    firstPickerId: data.readString('firstPickerId'),
    goalsSince: data.readString('goalsSince'),
  );
}

GameRoundEvent parseBridgeEvent(
  String eventName,
  BattleEventHeader header,
  JsonObjectReader data,
) {
  switch (eventName) {
    case 'bridge:turn':
      return BridgeTurnStarted(
        serverTime: header.serverTime,
        battleId: header.battleId,
        seq: header.seq,
        roundNo: data.readInt('roundNo'),
        participantId: data.readString('participantId'),
        pickDeadlineAt: data.readTimestamp('pickDeadlineAt'),
      );
    case 'bridge:question':
      return BridgeQuestionAsked(
        serverTime: header.serverTime,
        battleId: header.battleId,
        seq: header.seq,
        roundNo: data.readInt('roundNo'),
        line: data.readInt('line'),
        clubs: [
          for (final club in data.readObjectList('clubs')) readEntityRef(club),
        ],
        wasPickedByServer: data.readBool('auto'),
        answerDeadlineAt: data.readTimestamp('answerDeadlineAt'),
      );
    case 'bridge:drawn':
      final scorer = data.readOptionalObject('scorer');
      final matched = data.readOptionalObject('entity');
      return BridgeLineDrawn(
        serverTime: header.serverTime,
        battleId: header.battleId,
        seq: header.seq,
        roundNo: data.readInt('roundNo'),
        line: data.readInt('line'),
        participantId: data.readString('participantId'),
        isRight: data.readBool('right'),
        result: data.readString('result'),
        scorer: scorer == null ? null : readEntityRef(scorer),
        evidence: data.json.containsKey('evidence')
            ? data.readStringList('evidence')
            : const [],
        entity: matched == null ? null : readEntityRef(matched),
        closedSquares: [
          for (final square in data.readObjectList('squares'))
            BridgeSquareClosed(
              square: square.readInt('square'),
              ownerId: square.readOptionalString('ownerId'),
            ),
        ],
        scores: readIntMap(data.readObject('scores')),
      );
  }
  throw FormatException('$eventName is not a BRIDGE event');
}

List<BridgeLine> readBridgeLines(List<JsonObjectReader> lines) => [
  for (final line in lines)
    BridgeLine(
      line: line.readInt('line'),
      from: line.readInt('from'),
      to: line.readInt('to'),
    ),
];
