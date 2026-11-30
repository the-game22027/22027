import 'package:the_game/features/battles/engine/domain/models/current_round.dart';
import 'package:the_game/features/battles/engine/domain/models/round_context.dart';
import 'package:the_game/features/battles/games/radar/domain/events/radar_events.dart';
import 'package:the_game/features/battles/games/radar/domain/models/radar_round.dart';

/// The `RADAR` round after [event] (`08` §22): pure, from server events only.
CurrentRound? applyRadarEvent(
  CurrentRound? round,
  RadarEvent event,
  RoundContext context,
) {
  switch (event) {
    case RadarRoundStarted():
      return RadarRound(
        roundNo: event.roundNo,
        axes: event.axes,
        cards: event.cards,
        hideDeadlineAt: event.hideDeadlineAt,
        maxGuesses: event.maxGuesses,
        scoutsLeft: event.scoutsLeft,
      );
    case RadarPlayerHid() when round is RadarRound:
      return round.copyWith(hiddenBy: {...round.hiddenBy, event.participantId});
    case RadarHuntStarted() when round is RadarRound:
      return round.copyWith(
        phase: RadarPhase.hunting,
        huntDeadlineAt: event.huntDeadlineAt,
        maxGuesses: event.maxGuesses,
        hidden: event.hidden ?? round.hidden,
      );
    case RadarReadingReceived() when round is RadarRound:
      final who = event.guess.participantId;
      final already = round.guessesOf(who);
      // A reading replayed after a snapshot is already there.
      if (already.any((guess) => guess.guessNo >= event.guess.guessNo)) {
        return round;
      }
      return round.copyWith(
        guessesByParticipant: {
          ...round.guessesByParticipant,
          who: [...already, event.guess],
        },
      );
    default:
      return round;
  }
}
