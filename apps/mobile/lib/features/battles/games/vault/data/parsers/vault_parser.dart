import 'package:the_game/core/json/json_object_reader.dart';
import 'package:the_game/features/battles/engine/data/parsers/battle_event_header.dart';
import 'package:the_game/features/battles/engine/domain/events/game_round_event.dart';
import 'package:the_game/features/battles/games/vault/domain/events/vault_events.dart';

GameRoundStarted parseVaultRoundStart(
  BattleEventHeader header,
  JsonObjectReader data,
) {
  return VaultRoundStarted(
    serverTime: header.serverTime,
    battleId: header.battleId,
    seq: header.seq,
    roundNo: data.readInt('roundNo'),
    questions: data.readStringList('questions'),
    slotCount: data.readInt('slotCount'),
    roundDeadlineAt: data.readTimestamp('roundDeadlineAt'),
    firstLeakAt: data.readOptionalTimestamp('firstLeakAt'),
  );
}

GameRoundEvent parseVaultEvent(
  String eventName,
  BattleEventHeader header,
  JsonObjectReader data,
) {
  switch (eventName) {
    case 'vault:tried':
      return VaultTried(
        serverTime: header.serverTime,
        battleId: header.battleId,
        seq: header.seq,
        roundNo: data.readInt('roundNo'),
        participantId: data.readString('participantId'),
        tries: data.readInt('tries'),
      );
    case 'vault:leak':
      return VaultAnswerLeaked(
        serverTime: header.serverTime,
        battleId: header.battleId,
        seq: header.seq,
        roundNo: data.readInt('roundNo'),
        position: data.readInt('position'),
        answer: data.readInt('answer'),
        nextLeakAt: data.readOptionalTimestamp('nextLeakAt'),
      );
  }
  throw FormatException('$eventName is not a VAULT event');
}
