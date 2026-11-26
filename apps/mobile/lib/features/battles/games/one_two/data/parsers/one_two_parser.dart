import 'package:the_game/core/json/entity_ref_reader.dart';
import 'package:the_game/core/json/json_object_reader.dart';
import 'package:the_game/features/battles/engine/data/parsers/battle_event_header.dart';
import 'package:the_game/features/battles/engine/domain/events/game_round_event.dart';
import 'package:the_game/features/battles/games/one_two/domain/events/one_two_events.dart';

GameRoundStarted parseOneTwoRoundStart(
  BattleEventHeader header,
  JsonObjectReader data,
) {
  return OneTwoRoundStarted(
    serverTime: header.serverTime,
    battleId: header.battleId,
    seq: header.seq,
    roundNo: data.readInt('roundNo'),
    seed: readEntityRef(data.readObject('seed')),
    passerId: data.readString('passerId'),
  );
}

GameRoundEvent parseOneTwoEvent(
  String eventName,
  BattleEventHeader header,
  JsonObjectReader data,
) {
  switch (eventName) {
    case 'oneTwo:offer':
      return OneTwoOffered(
        serverTime: header.serverTime,
        battleId: header.battleId,
        seq: header.seq,
        roundNo: data.readInt('roundNo'),
        ball: readEntityRef(data.readObject('ball')),
        passerId: data.readString('passerId'),
        passTypes: data.readStringList('passTypes'),
        pickDeadlineAt: data.readTimestamp('pickDeadlineAt'),
      );
    case 'oneTwo:passed':
      return OneTwoPassed(
        serverTime: header.serverTime,
        battleId: header.battleId,
        seq: header.seq,
        roundNo: data.readInt('roundNo'),
        passType: data.readString('passType'),
        receiverId: data.readString('receiverId'),
        answerDeadlineAt: data.readTimestamp('answerDeadlineAt'),
        isRandom: data.readBool('random'),
      );
    case 'oneTwo:returned':
      return OneTwoReturned(
        serverTime: header.serverTime,
        battleId: header.battleId,
        seq: header.seq,
        roundNo: data.readInt('roundNo'),
        entity: readEntityRef(data.readObject('entity')),
        passType: data.readString('passType'),
        evidence: data.readString('evidence'),
        participantId: data.readString('participantId'),
      );
    case 'oneTwo:missed':
      final entity = data.readOptionalObject('entity');
      return OneTwoMissed(
        serverTime: header.serverTime,
        battleId: header.battleId,
        seq: header.seq,
        roundNo: data.readInt('roundNo'),
        participantId: data.readString('participantId'),
        reason: data.readString('reason'),
        entity: entity == null ? null : readEntityRef(entity),
      );
  }
  throw FormatException('$eventName is not a ONE_TWO event');
}
