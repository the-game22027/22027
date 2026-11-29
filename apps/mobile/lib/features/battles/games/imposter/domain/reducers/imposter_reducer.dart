import 'package:the_game/features/battles/engine/domain/models/current_round.dart';
import 'package:the_game/features/battles/engine/domain/models/round_context.dart';
import 'package:the_game/features/battles/games/imposter/domain/events/imposter_events.dart';
import 'package:the_game/features/battles/games/imposter/domain/models/imposter_round.dart';

/// The `IMPOSTER` round after [event] (`08 §18`): pure, from server events only.
CurrentRound? applyImposterEvent(
  CurrentRound? round,
  ImposterEvent event,
  RoundContext context,
) {
  switch (event) {
    case ImposterRoundStarted():
      return ImposterRound(
        roundNo: event.roundNo,
        order: event.order,
        clueRounds: event.clueRounds,
        maxClueLength: event.maxClueLength,
        isImposter: event.isImposter,
        secret: event.secret,
      );
    case ImposterTurnStarted() when round is ImposterRound:
      return round.copyWith(turn: () => event.turn);
    case ImposterClueGiven() when round is ImposterRound:
      return round.copyWith(clues: [...round.clues, event.clue]);
    case ImposterVoteOpened() when round is ImposterRound:
      return round.copyWith(
        phase: ImposterPhase.voting,
        turn: () => null,
        voteDeadlineAt: event.voteDeadlineAt,
      );
    case ImposterVoted() when round is ImposterRound:
      if (round.votedParticipantIds.contains(event.participantId)) return round;
      return round.copyWith(
        votedParticipantIds: [
          ...round.votedParticipantIds,
          event.participantId,
        ],
      );
    case ImposterRevealed() when round is ImposterRound:
      return round.copyWith(
        phase: event.isCaught ? ImposterPhase.guessing : ImposterPhase.closed,
        imposterId: event.imposterId,
        votes: event.votes,
        isCaught: event.isCaught,
        guessDeadlineAt: () => event.guessDeadlineAt,
      );
    default:
      return round;
  }
}
