import 'package:the_game/core/json/json_object_reader.dart';
import 'package:the_game/features/battles/engine/domain/models/current_round.dart';
import 'package:the_game/features/battles/engine/domain/models/round_context.dart';
import 'package:the_game/features/battles/games/radar/domain/models/radar_axis.dart';
import 'package:the_game/features/battles/games/radar/domain/models/radar_readers.dart';
import 'package:the_game/features/battles/games/radar/domain/models/radar_round.dart';

/// `currentRound` of a `battle:snapshot` (`WEBSOCKET.md` §4.3): the phase, the deadlines, your own
/// deal and hidden card, who has hidden, every reading (yours in full, the rival's as colours),
/// and your scout. The snapshot does not repeat the axes: the round before it, or the defaults.
RadarRound readRadarSnapshotRound(
  JsonObjectReader round,
  CurrentRound? previous,
  RoundContext context,
) {
  final readings = round.readObjectList('readings');
  return RadarRound(
    roundNo: round.readInt('roundNo'),
    phase: switch (round.readString('phase')) {
      'HUNTING' => RadarPhase.hunting,
      'CLOSED' => RadarPhase.closed,
      _ => RadarPhase.hiding,
    },
    axes: previous is RadarRound ? previous.axes : defaultRadarAxes,
    cards: readRadarCards(round, 'cards'),
    hideDeadlineAt: round.readOptionalTimestamp('hideDeadlineAt'),
    huntDeadlineAt: round.readOptionalTimestamp('huntDeadlineAt'),
    hidden: switch (round.readOptionalObject('hidden')) {
      final card? => readRadarCard(card),
      null => null,
    },
    hiddenBy: round.readStringList('hiddenBy').toSet(),
    maxGuesses: round.readInt('maxGuesses'),
    scoutsLeft: round.readInt('scoutsLeft'),
    scout: switch (round.readOptionalObject('scout')) {
      final scout? => RadarScout(
        axis: findRadarAxisByCode(scout.readString('axis')),
        value: readRadarValue(scout.readObject('value')),
      ),
      null => null,
    },
    guessesByParticipant: {
      for (final reading in readings)
        reading.readString('participantId'): [
          for (final guess in reading.readObjectList('guesses'))
            readRadarGuess(guess),
        ],
    },
  );
}
