/// Which buzzer screen to show (the artboards on the buzzer page), read from what the server sent.
/// The app decides nothing: who holds the buzz, who is locked out and who won are all server facts.
library;

import 'package:the_game/features/battles/engine/domain/events/battle_flow_events.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/games/reveal/domain/events/reveal_events.dart';
import 'package:the_game/features/battles/games/reveal/domain/models/reveal_round.dart';

sealed class BuzzerMoment {
  const BuzzerMoment();
}

/// Clues are coming and the buzzer is free (`BuzzerReveal`), maybe right after the rival's
/// wrong answer (`BuzzerRivalWrong`).
class BuzzerRevealing extends BuzzerMoment {
  const BuzzerRevealing(this.round, {this.rivalWrongAnswer});

  final RevealRound round;
  final WrongAnswerGiven? rivalWrongAnswer;
}

/// I hold the buzz and type (`BuzzerAnswering`).
class BuzzerAnswering extends BuzzerMoment {
  const BuzzerAnswering(this.round);

  final RevealRound round;
}

/// The rival holds the buzz (`BuzzerRivalAnswering`).
class BuzzerRivalAnswering extends BuzzerMoment {
  const BuzzerRivalAnswering(this.round, this.rivalParticipantId);

  final RevealRound round;
  final String rivalParticipantId;
}

/// I answered wrong or ran out of time: no more buzzing this round (`BuzzerLockedOut`).
class BuzzerLockedOut extends BuzzerMoment {
  const BuzzerLockedOut(this.round, {this.myWrongAnswer});

  final RevealRound round;
  final WrongAnswerGiven? myWrongAnswer;
}

/// The round is over (`BuzzerResult` when I won, `BuzzerRoundLost` otherwise).
class BuzzerRoundOver extends BuzzerMoment {
  const BuzzerRoundOver(this.result, {required this.didIWin});

  final RoundEnded result;
  final bool didIWin;
}

/// Between rounds with nothing to show yet.
class BuzzerWaiting extends BuzzerMoment {
  const BuzzerWaiting();
}

BuzzerMoment findBuzzerMoment(BattleState battle) {
  final me = battle.youParticipantId;
  final round = battle.currentRound;
  if (round is RevealRound) {
    final holder = round.buzzHolderParticipantId;
    if (holder == me) return BuzzerAnswering(round);
    if (holder != null) return BuzzerRivalAnswering(round, holder);
    final lastWrong = round.lastWrongAnswer;
    if (round.lockedOutParticipantIds.contains(me)) {
      return BuzzerLockedOut(
        round,
        myWrongAnswer: lastWrong?.participantId == me ? lastWrong : null,
      );
    }
    return BuzzerRevealing(
      round,
      rivalWrongAnswer: lastWrong != null && lastWrong.participantId != me
          ? lastWrong
          : null,
    );
  }
  final last = battle.finishedRounds.lastOrNull;
  if (last != null && battle.roundsStartedInSegment > 0) {
    return BuzzerRoundOver(
      last,
      didIWin: last.winnerParticipantIds.contains(me),
    );
  }
  return const BuzzerWaiting();
}

/// The round being played in [moment], or null between rounds.
RevealRound? findLiveRound(BuzzerMoment moment) => switch (moment) {
  BuzzerRevealing(:final round) ||
  BuzzerAnswering(:final round) ||
  BuzzerRivalAnswering(:final round) ||
  BuzzerLockedOut(:final round) => round,
  BuzzerRoundOver() || BuzzerWaiting() => null,
};

/// Whether the reveal is running, stopped by a buzz, or going on after a wrong answer.
enum BuzzerRevealFlow { running, paused, goingOn }

BuzzerRevealFlow findRevealFlowOf(BuzzerMoment moment) => switch (moment) {
  BuzzerRevealing(rivalWrongAnswer: _?) ||
  BuzzerLockedOut() => BuzzerRevealFlow.goingOn,
  BuzzerAnswering() || BuzzerRivalAnswering() => BuzzerRevealFlow.paused,
  _ => BuzzerRevealFlow.running,
};
