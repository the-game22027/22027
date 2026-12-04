import 'package:the_game/core/json/json_object_reader.dart';
import 'package:the_game/features/battles/engine/data/parsers/battle_event_header.dart';
import 'package:the_game/features/battles/engine/domain/events/game_round_event.dart';
import 'package:the_game/features/battles/games/who_holds/data/parsers/who_holds_readers.dart';
import 'package:the_game/features/battles/games/who_holds/domain/events/who_holds_events.dart';
import 'package:the_game/features/battles/games/who_holds/domain/models/who_holds_models.dart';

GameRoundStarted parseWhoHoldsRoundStart(
  BattleEventHeader header,
  JsonObjectReader data,
) => WhoHoldsRoundStarted(
  serverTime: header.serverTime,
  battleId: header.battleId,
  seq: header.seq,
  roundNo: data.readInt('roundNo'),
  phase: findWhoHoldsPhaseByCode(data.readOptionalString('phase') ?? 'PICKING'),
  hostParticipantId: data.readOptionalString('hostParticipantId'),
  pickDeadlineAt: data.readTimestamp('pickDeadlineAt'),
  flipMs: data.readOptionalInt('flipMs') ?? 5000,
  starAt: data.readOptionalInt('starAt') ?? 15,
  wrongLockMs: data.readOptionalInt('wrongLockMs') ?? 4000,
  seats: [
    if (data.json.containsKey('seats'))
      for (final seat in data.readObjectList('seats')) readWhoHoldsSeat(seat),
  ],
);

GameRoundEvent parseWhoHoldsEvent(
  String eventName,
  BattleEventHeader header,
  JsonObjectReader data,
) {
  final roundNo = data.readInt('roundNo');
  switch (eventName) {
    case 'whoHolds:conditions':
      return WhoHoldsConditionsReceived(
        serverTime: header.serverTime,
        battleId: header.battleId,
        seq: header.seq,
        roundNo: roundNo,
        pending: readWhoHoldsPendingConditions(data),
      );
    case 'whoHolds:seat':
      return WhoHoldsSeatChanged(
        serverTime: header.serverTime,
        battleId: header.battleId,
        seq: header.seq,
        roundNo: roundNo,
        participantId: data.readString('participantId'),
        state: findWhoHoldsSeatStateByCode(data.readString('state')),
      );
    case 'whoHolds:card':
      return WhoHoldsCardPlaced(
        serverTime: header.serverTime,
        battleId: header.battleId,
        seq: header.seq,
        roundNo: roundNo,
        card: readWhoHoldsCard(data),
      );
    case 'whoHolds:started':
      return WhoHoldsStarted(
        serverTime: header.serverTime,
        battleId: header.battleId,
        seq: header.seq,
        roundNo: roundNo,
        nextFlipAt: data.readTimestamp('nextFlipAt'),
      );
    case 'whoHolds:flip':
      return WhoHoldsTileFlipped(
        serverTime: header.serverTime,
        battleId: header.battleId,
        seq: header.seq,
        roundNo: roundNo,
        participantId: data.readString('participantId'),
        cardNo: data.readInt('cardNo'),
        tileIndex: data.readInt('tile'),
        axis: findWhoHoldsAxisByCode(data.readString('axis')),
        value: readWhoHoldsTileValue(data.readObject('value')),
        nextFlipAt: data.readTimestamp('nextFlipAt'),
      );
    case 'whoHolds:named':
      final guesserId = data.readString('guesserId');
      return WhoHoldsCardNamed(
        serverTime: header.serverTime,
        battleId: header.battleId,
        seq: header.seq,
        roundNo: roundNo,
        guesserId: guesserId,
        participantId: data.readString('participantId'),
        cardNo: data.readInt('cardNo'),
        entityName: data.readObject('entity').readString('name'),
        openTiles: data.readInt('openTiles'),
        points: readIntMap(data.readObject('points'))[guesserId] ?? 0,
        counts: readIntMap(data.readObject('counts')),
      );
    case 'whoHolds:missed':
      return WhoHoldsGuessMissed(
        serverTime: header.serverTime,
        battleId: header.battleId,
        seq: header.seq,
        roundNo: roundNo,
        guesserId: data.readString('guesserId'),
        participantId: data.readString('participantId'),
        cardNo: data.readInt('cardNo'),
      );
    case 'whoHolds:survived':
      final participantId = data.readString('participantId');
      return WhoHoldsCardSurvived(
        serverTime: header.serverTime,
        battleId: header.battleId,
        seq: header.seq,
        roundNo: roundNo,
        participantId: participantId,
        cardNo: data.readInt('cardNo'),
        entityName: data.readObject('entity').readString('name'),
        points: readIntMap(data.readObject('points'))[participantId] ?? 0,
        counts: readIntMap(data.readObject('counts')),
      );
    case 'whoHolds:star':
      // `stars` is every player's total (`{ [id]: n }`, WEBSOCKET.md §4); only the winner's changes.
      final starWinnerId = data.readString('participantId');
      return WhoHoldsStarEarned(
        serverTime: header.serverTime,
        battleId: header.battleId,
        seq: header.seq,
        roundNo: roundNo,
        participantId: starWinnerId,
        stars: readIntMap(data.readObject('stars'))[starWinnerId] ?? 0,
        counts: readIntMap(data.readObject('counts')),
      );
    case 'whoHolds:left':
      return WhoHoldsPlayerLeft(
        serverTime: header.serverTime,
        battleId: header.battleId,
        seq: header.seq,
        roundNo: roundNo,
        participantId: data.readString('participantId'),
        cardNo: data.readOptionalInt('cardNo'),
        entityName: data.readOptionalObject('entity')?.readString('name'),
      );
  }
  throw FormatException('$eventName is not a WHO_HOLDS event');
}
