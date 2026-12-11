/// What a change of the buzzer screen means for me, read from the server's events only
/// (`games-ux-pass.md` §2.2–2.3, `sound-and-haptics.md`): the app never decides who holds the
/// buzz, it reacts when `round:buzzed` or `round:wrong` says so.
library;

import 'package:the_game/features/battles/games/reveal/presentation/view_models/buzzer_moment.dart';

/// My press of the buzzer in the current round, on this phone only.
enum BuzzPressStatus {
  idle,

  /// I pressed and the server has not named the holder yet: a ring turns, nothing more.
  waitingForServer,

  /// The rival's buzz reached the server first (`round:buzzed` with them, or `BUZZ_TAKEN`).
  lostTheRace,
}

/// A server event that plays a haptic on the buzzer screen.
enum BuzzerFeedback {
  /// `round:buzzed` named me: slam, and «الإجابة معاك!».
  myBuzz,

  /// `round:buzzed` named the rival while I was not pressing: thud.
  rivalBuzz,

  /// `round:buzzed` named the rival right after my press: no, and «{name} سبقك!».
  lostTheRace,

  /// `round:wrong` named me, a wrong answer or my time ran out: no.
  myWrong,
}

/// The feedback for the change from [before] to [after], given my [pressStatus] before it; null
/// for anything else (a clue, a rebuild, the round's end, which the result screen plays itself,
/// or a lost race already told by the `BUZZ_TAKEN` ack).
BuzzerFeedback? findBuzzerFeedback({
  required BuzzerMoment before,
  required BuzzerMoment after,
  required BuzzPressStatus pressStatus,
}) {
  switch (after) {
    case BuzzerAnswering() when before is! BuzzerAnswering:
      return BuzzerFeedback.myBuzz;
    case BuzzerRivalAnswering(:final rivalParticipantId)
        when before is! BuzzerRivalAnswering ||
            before.rivalParticipantId != rivalParticipantId:
      return switch (pressStatus) {
        BuzzPressStatus.idle => BuzzerFeedback.rivalBuzz,
        BuzzPressStatus.waitingForServer => BuzzerFeedback.lostTheRace,
        BuzzPressStatus.lostTheRace => null,
      };
    case BuzzerLockedOut(myWrongAnswer: _?) when before is BuzzerAnswering:
      return BuzzerFeedback.myWrong;
    default:
      return null;
  }
}
