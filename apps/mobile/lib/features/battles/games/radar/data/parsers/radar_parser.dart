import 'package:the_game/core/json/json_object_reader.dart';
import 'package:the_game/features/battles/engine/data/parsers/battle_event_header.dart';
import 'package:the_game/features/battles/engine/domain/events/game_round_event.dart';
import 'package:the_game/features/battles/games/radar/domain/events/radar_events.dart';
import 'package:the_game/features/battles/games/radar/domain/models/radar_axis.dart';
import 'package:the_game/features/battles/games/radar/domain/models/radar_readers.dart';

GameRoundStarted parseRadarRoundStart(
  BattleEventHeader header,
  JsonObjectReader data,
) => RadarRoundStarted(
  serverTime: header.serverTime,
  battleId: header.battleId,
  seq: header.seq,
  roundNo: data.readInt('roundNo'),
  cards: readRadarCards(data, 'cards'),
  axes: [
    for (final code in data.readStringList('axes')) findRadarAxisByCode(code),
  ],
  maxGuesses: data.readInt('maxGuesses'),
  scoutsLeft: data.readInt('scoutsLeft'),
  hideDeadlineAt: data.readTimestamp('hideDeadlineAt'),
);

GameRoundEvent parseRadarEvent(
  String eventName,
  BattleEventHeader header,
  JsonObjectReader data,
) {
  switch (eventName) {
    case 'radar:hidden':
      return RadarPlayerHid(
        serverTime: header.serverTime,
        battleId: header.battleId,
        seq: header.seq,
        roundNo: data.readInt('roundNo'),
        participantId: data.readString('participantId'),
        isAuto: data.readOptionalBool('auto') ?? false,
      );
    case 'radar:hunt':
      return RadarHuntStarted(
        serverTime: header.serverTime,
        battleId: header.battleId,
        seq: header.seq,
        roundNo: data.readInt('roundNo'),
        huntDeadlineAt: data.readTimestamp('huntDeadlineAt'),
        maxGuesses: data.readInt('maxGuesses'),
        hidden: switch (data.readOptionalObject('hidden')) {
          final card? => readRadarCard(card),
          null => null,
        },
      );
    case 'radar:read':
      return RadarReadingReceived(
        serverTime: header.serverTime,
        battleId: header.battleId,
        seq: header.seq,
        roundNo: data.readInt('roundNo'),
        guess: readRadarGuess(data),
      );
  }
  throw FormatException('$eventName is not a RADAR event');
}
