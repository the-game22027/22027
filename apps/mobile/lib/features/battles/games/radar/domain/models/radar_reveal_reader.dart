import 'package:the_game/core/json/entity_ref_reader.dart';
import 'package:the_game/core/json/json_object_reader.dart';
import 'package:the_game/features/battles/engine/domain/events/battle_flow_events.dart';
import 'package:the_game/features/battles/games/radar/domain/models/radar_readers.dart';
import 'package:the_game/features/battles/games/radar/domain/models/radar_reveal.dart';

/// Reads the reveal of a `RADAR` round, or null for another game's reveal (it has no `readings`).
RadarReveal? tryReadRadarReveal(RoundEnded ended) {
  if (!ended.reveal.containsKey('readings')) return null;
  final reveal = JsonObjectReader(ended.reveal, 'radar reveal');
  return RadarReveal(
    roundNo: ended.roundNo,
    outcome: switch (reveal.readString('outcome')) {
      'FOUND' => RadarOutcome.found,
      'FORFEIT' => RadarOutcome.forfeit,
      _ => RadarOutcome.nobodyFound,
    },
    finderId: reveal.readOptionalString('finderId'),
    hidden: [
      for (final player in reveal.readObjectList('hidden'))
        RadarHiddenPlayer(
          hiderId: player.readString('hiderId'),
          entity: readEntityRef(player.readObject('entity')),
        ),
    ],
    guessesByParticipant: {
      for (final reading in reveal.readObjectList('readings'))
        reading.readString('participantId'): [
          for (final (index, guess)
              in reading.readObjectList('guesses').indexed)
            readRadarGuess(
              guess,
              participantId: reading.readString('participantId'),
              guessNo: index + 1,
            ),
        ],
    },
    bestHits: readIntMap(reveal.readObject('bestHits')),
    winnerIds: ended.winnerParticipantIds,
    pointsByParticipant: ended.pointsByParticipant,
  );
}
