import 'package:the_game/core/json/json_object_reader.dart';
import 'package:the_game/features/battles/engine/data/parsers/battle_event_header.dart';
import 'package:the_game/features/battles/engine/domain/events/game_round_event.dart';
import 'package:the_game/features/battles/games/forged/domain/events/forged_events.dart';
import 'package:the_game/features/battles/games/forged/domain/models/forged_card_reader.dart';
import 'package:the_game/features/battles/games/forged/domain/models/forged_round.dart';

/// `{ foundAndNamed, foundOnly, fooled, cleanCalled }`; missing values count as 0.
ForgedPointValues readForgedPointValues(JsonObjectReader? values) =>
    ForgedPointValues(
      foundAndNamed: values?.readOptionalInt('foundAndNamed') ?? 0,
      foundOnly: values?.readOptionalInt('foundOnly') ?? 0,
      fooled: values?.readOptionalInt('fooled') ?? 0,
      cleanCalled: values?.readOptionalInt('cleanCalled') ?? 0,
    );

ForgedPhase findForgedPhaseByCode(String code) => switch (code) {
  'INVESTIGATE' => ForgedPhase.investigate,
  'CLOSED' => ForgedPhase.closed,
  _ => ForgedPhase.forge,
};

GameRoundStarted parseForgedRoundStart(
  BattleEventHeader header,
  JsonObjectReader data,
) {
  final tools = data.readOptionalObject('toolsLeft');
  return ForgedRoundStarted(
    serverTime: header.serverTime,
    battleId: header.battleId,
    seq: header.seq,
    roundNo: data.readInt('roundNo'),
    cleanBluffsLeft: tools?.readOptionalInt('cleanBluff') ?? 0,
    lensesLeft: tools?.readOptionalInt('lens') ?? 0,
    pointValues: readForgedPointValues(data.readOptionalObject('pointValues')),
  );
}

GameRoundEvent parseForgedEvent(
  String eventName,
  BattleEventHeader header,
  JsonObjectReader data,
) {
  switch (eventName) {
    case 'forged:forge':
      return ForgedForgeOpened(
        serverTime: header.serverTime,
        battleId: header.battleId,
        seq: header.seq,
        roundNo: data.readInt('roundNo'),
        card: readForgedCard(data.readObject('card')),
        forgeableSlotIds: data.readStringList('forgeableSlotIds'),
        forgeDeadlineAt: data.readTimestamp('forgeDeadlineAt'),
      );
    case 'forged:progress':
      return ForgedProgressed(
        serverTime: header.serverTime,
        battleId: header.battleId,
        seq: header.seq,
        roundNo: data.readInt('roundNo'),
        phase: findForgedPhaseByCode(data.readString('phase')),
        doneParticipantIds: data.readStringList('doneParticipantIds').toSet(),
      );
    case 'forged:investigate':
      return ForgedInvestigateOpened(
        serverTime: header.serverTime,
        battleId: header.battleId,
        seq: header.seq,
        roundNo: data.readInt('roundNo'),
        card: readForgedCard(data.readObject('card')),
        investigateDeadlineAt: data.readTimestamp('investigateDeadlineAt'),
      );
  }
  throw FormatException('$eventName is not a FORGED event');
}
