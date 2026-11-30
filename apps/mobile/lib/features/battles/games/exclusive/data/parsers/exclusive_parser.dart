import 'package:the_game/core/json/json_object_reader.dart';
import 'package:the_game/features/battles/engine/data/parsers/battle_event_header.dart';
import 'package:the_game/features/battles/engine/domain/events/game_round_event.dart';
import 'package:the_game/features/battles/games/exclusive/data/parsers/exclusive_readers.dart';
import 'package:the_game/features/battles/games/exclusive/domain/events/exclusive_events.dart';

GameRoundStarted parseExclusiveRoundStart(
  BattleEventHeader header,
  JsonObjectReader data,
) => ExclusiveRoundStarted(
  serverTime: header.serverTime,
  battleId: header.battleId,
  seq: header.seq,
  roundNo: data.readInt('roundNo'),
  captainId: data.readString('captainId'),
  order: data.readStringList('order'),
  lists: readExclusiveListOptions(data.readObjectList('lists')),
  pickDeadlineAt: data.readTimestamp('pickDeadlineAt'),
);

GameRoundEvent parseExclusiveEvent(
  String eventName,
  BattleEventHeader header,
  JsonObjectReader data,
) {
  switch (eventName) {
    case 'exclusive:picked':
      return ExclusiveListPicked(
        serverTime: header.serverTime,
        battleId: header.battleId,
        seq: header.seq,
        roundNo: data.readInt('roundNo'),
        picked: readExclusivePickedList(data),
      );
    case 'exclusive:progress':
      return ExclusiveProgressed(
        serverTime: header.serverTime,
        battleId: header.battleId,
        seq: header.seq,
        roundNo: data.readInt('roundNo'),
        participantId: data.readString('participantId'),
        progress: readExclusiveProgress(data),
      );
  }
  throw FormatException('$eventName is not an EXCLUSIVE event');
}
