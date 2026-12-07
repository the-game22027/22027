import 'package:the_game/core/json/entity_ref_reader.dart';
import 'package:the_game/core/json/json_object_reader.dart';
import 'package:the_game/features/battles/engine/data/parsers/battle_event_header.dart';
import 'package:the_game/features/battles/engine/domain/events/game_round_event.dart';
import 'package:the_game/features/battles/games/lineup/domain/events/lineup_events.dart';
import 'package:the_game/features/battles/games/lineup/domain/models/lineup_point_values.dart';
import 'package:the_game/features/battles/games/lineup/domain/models/lineup_round.dart';
import 'package:the_game/features/battles/games/lineup/domain/models/lineup_teams.dart';

GameRoundStarted parseLineupRoundStart(
  BattleEventHeader header,
  JsonObjectReader data,
) {
  return LineupRoundStarted(
    serverTime: header.serverTime,
    battleId: header.battleId,
    seq: header.seq,
    roundNo: data.readInt('roundNo'),
    title: data.readString('title'),
    teams: readLineupTeams(data),
    slots: readLineupSlots(data.readObjectList('slots')),
    shown: [
      for (final name in data.readObjectList('shown')) readEntityRef(name),
    ],
    pointValues: LineupPointValues.fromJson(data.readObject('pointValues')),
    roundDeadlineAt: data.readTimestamp('roundDeadlineAt'),
    hintsAt: data.readOptionalTimestamp('hintsAt'),
  );
}

GameRoundEvent parseLineupEvent(
  String eventName,
  BattleEventHeader header,
  JsonObjectReader data,
) {
  switch (eventName) {
    case 'lineup:placed':
      return LineupNamePlaced(
        serverTime: header.serverTime,
        battleId: header.battleId,
        seq: header.seq,
        roundNo: data.readInt('roundNo'),
        slot: data.readInt('slot'),
        player: readEntityRef(data.readObject('player')),
        participantId: data.readOptionalString('participantId'),
        points: readIntMap(data.readObject('points')),
      );
    case 'lineup:wrong':
      final wrongName = data.readOptionalObject('player');
      return LineupWrongName(
        serverTime: header.serverTime,
        battleId: header.battleId,
        seq: header.seq,
        roundNo: data.readInt('roundNo'),
        participantId: data.readString('participantId'),
        player: wrongName == null ? null : readEntityRef(wrongName),
      );
    case 'lineup:accused':
      final fake = data.readOptionalObject('player');
      return LineupAccused(
        serverTime: header.serverTime,
        battleId: header.battleId,
        seq: header.seq,
        roundNo: data.readInt('roundNo'),
        participantId: data.readString('participantId'),
        isRight: data.readBool('right'),
        points: readIntMap(data.readObject('points')),
        player: fake == null ? null : readEntityRef(fake),
      );
    case 'lineup:hint':
      return LineupHintsGiven(
        serverTime: header.serverTime,
        battleId: header.battleId,
        seq: header.seq,
        roundNo: data.readInt('roundNo'),
        letters: readLineupLetters(data.readObjectList('letters')),
      );
  }
  throw FormatException('$eventName is not a LINEUP event');
}

List<LineupSlotSpec> readLineupSlots(List<JsonObjectReader> slots) => [
  for (final slot in slots) LineupSlotSpec.fromJson(slot),
];

Map<int, String> readLineupLetters(List<JsonObjectReader> letters) => {
  for (final letter in letters)
    letter.readInt('slot'): letter.readString('letter'),
};
