import 'package:the_game/core/json/entity_ref_reader.dart';
import 'package:the_game/core/json/json_object_reader.dart';
import 'package:the_game/features/battles/engine/data/parsers/battle_event_header.dart';
import 'package:the_game/features/battles/engine/domain/events/game_round_event.dart';
import 'package:the_game/features/battles/games/thread/domain/events/thread_events.dart';
import 'package:the_game/features/battles/games/thread/domain/models/thread_round.dart';

GameRoundStarted parseThreadRoundStart(
  BattleEventHeader header,
  JsonObjectReader data,
) {
  return ThreadRoundStarted(
    serverTime: header.serverTime,
    battleId: header.battleId,
    seq: header.seq,
    roundNo: data.readInt('roundNo'),
    roomCount: data.readInt('roomCount'),
    room: readThreadRoomView(data.readObject('room'))!,
    roundDeadlineAt: data.readTimestamp('roundDeadlineAt'),
    jumpsLeft: data.readInt('jumpsLeft'),
  );
}

GameRoundEvent parseThreadEvent(
  String eventName,
  BattleEventHeader header,
  JsonObjectReader data,
) {
  switch (eventName) {
    case 'thread:progress':
      return ThreadProgressed(
        serverTime: header.serverTime,
        battleId: header.battleId,
        seq: header.seq,
        roundNo: data.readInt('roundNo'),
        participantId: data.readString('participantId'),
        room: data.readInt('room'),
        hasJumped: data.readBool('jumped'),
        question: readThreadRoomView(data.readOptionalObject('question')),
      );
    case 'thread:locked':
      final matched = data.readOptionalObject('entity');
      return ThreadLockedOut(
        serverTime: header.serverTime,
        battleId: header.battleId,
        seq: header.seq,
        roundNo: data.readInt('roundNo'),
        participantId: data.readString('participantId'),
        lockedUntil: data.readTimestamp('lockedUntil'),
        entity: matched == null ? null : readEntityRef(matched),
        question: readThreadRoomView(data.readOptionalObject('question')),
      );
    case 'thread:jumped':
      return ThreadJumped(
        serverTime: header.serverTime,
        battleId: header.battleId,
        seq: header.seq,
        roundNo: data.readInt('roundNo'),
        participantId: data.readString('participantId'),
        room: data.readInt('room'),
        question: readThreadRoomView(data.readOptionalObject('question')),
      );
    case 'thread:hint':
      return ThreadHinted(
        serverTime: header.serverTime,
        battleId: header.battleId,
        seq: header.seq,
        roundNo: data.readInt('roundNo'),
        participantId: data.readString('participantId'),
        room: data.readInt('room'),
        letter: data.readOptionalString('letter'),
      );
  }
  throw FormatException('$eventName is not a THREAD event');
}

ThreadRoomView? readThreadRoomView(JsonObjectReader? room) => room == null
    ? null
    : ThreadRoomView(
        room: room.readInt('room'),
        question: room.readString('question'),
        isJumping: room.readOptionalBool('jumping') ?? false,
        hop: room.readOptionalString('hop'),
        hintAt: room.readOptionalTimestamp('hintAt'),
        letter: room.readOptionalString('letter'),
      );
