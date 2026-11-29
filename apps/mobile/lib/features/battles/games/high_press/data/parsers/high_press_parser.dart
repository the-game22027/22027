import 'package:the_game/core/json/entity_ref_reader.dart';
import 'package:the_game/core/json/json_object_reader.dart';
import 'package:the_game/features/battles/engine/data/parsers/battle_event_header.dart';
import 'package:the_game/features/battles/engine/domain/events/game_round_event.dart';
import 'package:the_game/features/battles/games/high_press/data/parsers/press_card_reader.dart';
import 'package:the_game/features/battles/games/high_press/domain/events/high_press_events.dart';

GameRoundStarted parseHighPressRoundStart(
  BattleEventHeader header,
  JsonObjectReader data,
) {
  return HighPressRoundStarted(
    serverTime: header.serverTime,
    battleId: header.battleId,
    seq: header.seq,
    roundNo: data.readInt('roundNo'),
    base: readPressCard(data.readObject('base')),
    pots: data.readIntList('pots'),
    pot: data.readInt('pot'),
    maxDepth: data.readInt('maxDepth'),
    claimMinDepth: data.readInt('claimMinDepth'),
    claimsLeft: readIntMap(data.readObject('claimsLeft')),
    burned: [
      for (final name in data.readObjectList('burned')) readEntityRef(name),
    ],
    firstTurnParticipantId: data.readString('firstTurnParticipantId'),
  );
}

GameRoundEvent parseHighPressEvent(
  String eventName,
  BattleEventHeader header,
  JsonObjectReader data,
) {
  switch (eventName) {
    case 'press:turn':
      return HighPressTurnStarted(
        serverTime: header.serverTime,
        battleId: header.battleId,
        seq: header.seq,
        roundNo: data.readInt('roundNo'),
        participantId: data.readString('participantId'),
        depth: data.readInt('depth'),
        pot: data.readInt('pot'),
        canStack: data.readBool('canStack'),
        canChallenge: data.readBool('canChallenge'),
        canClaim: data.readBool('canClaim'),
        turnDeadlineAt: data.readTimestamp('turnDeadlineAt'),
        cards: readDealtPressCards(data),
      );
    case 'press:stacked':
      return HighPressCardStacked(
        serverTime: header.serverTime,
        battleId: header.battleId,
        seq: header.seq,
        roundNo: data.readInt('roundNo'),
        participantId: data.readString('participantId'),
        card: readPressCard(data.readObject('card')),
        depth: data.readInt('depth'),
        pot: data.readInt('pot'),
      );
    case 'press:prove-started':
      return HighPressProofStarted(
        serverTime: header.serverTime,
        battleId: header.battleId,
        seq: header.seq,
        roundNo: data.readInt('roundNo'),
        kind: findPressProofKindByCode(data.readString('kind')),
        callerId: data.readString('callerId'),
        proverId: data.readString('proverId'),
        pot: data.readInt('pot'),
        proveDeadlineAt: data.readTimestamp('proveDeadlineAt'),
      );
  }
  throw FormatException('$eventName is not a HIGH_PRESS event');
}
