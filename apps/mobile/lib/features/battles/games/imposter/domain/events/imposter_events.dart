import 'package:the_game/core/models/entity_ref.dart';
import 'package:the_game/features/battles/engine/domain/events/game_round_event.dart';
import 'package:the_game/features/battles/engine/domain/models/current_round.dart';
import 'package:the_game/features/battles/engine/domain/models/round_context.dart';
import 'package:the_game/features/battles/games/imposter/domain/models/imposter_round.dart';
import 'package:the_game/features/battles/games/imposter/domain/reducers/imposter_reducer.dart';

/// Every `IMPOSTER` event; each applies itself through [applyImposterEvent].
sealed class ImposterEvent extends GameRoundEvent {
  const ImposterEvent({required super.serverTime, super.battleId, super.seq});

  @override
  CurrentRound? applyTo(CurrentRound? round, RoundContext context) =>
      applyImposterEvent(round, this, context);
}

/// `round:start` of an `IMPOSTER` round (`08` §18.2). [secret] is null for the imposter, who is
/// told only [isImposter]; it is never sent to them (`08` §18.3).
class ImposterRoundStarted extends ImposterEvent implements GameRoundStarted {
  const ImposterRoundStarted({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.order,
    required this.clueRounds,
    required this.maxClueLength,
    required this.isImposter,
    this.secret,
  });

  final int roundNo;

  /// The clue order, the same in every clue round.
  final List<String> order;
  final int clueRounds;
  final int maxClueLength;
  final bool isImposter;
  final EntityRef? secret;
}

/// `imposter:turn`: [participantId] gives clue number [clueRound] until [clueDeadlineAt].
class ImposterTurnStarted extends ImposterEvent {
  const ImposterTurnStarted({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.turn,
  });

  final int roundNo;
  final ImposterTurnView turn;
}

/// `imposter:clue`: a clue, or a missed turn when [ImposterClue.text] is null.
class ImposterClueGiven extends ImposterEvent {
  const ImposterClueGiven({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.clue,
  });

  final int roundNo;
  final ImposterClue clue;
}

/// `imposter:vote-open`: the clues are over; vote until [voteDeadlineAt].
class ImposterVoteOpened extends ImposterEvent {
  const ImposterVoteOpened({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.voteDeadlineAt,
  });

  final int roundNo;
  final DateTime voteDeadlineAt;
}

/// `imposter:voted`: that [participantId] voted, never for whom.
class ImposterVoted extends ImposterEvent {
  const ImposterVoted({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.participantId,
  });

  final int roundNo;
  final String participantId;
}

/// `imposter:revealed`: the vote is over. A caught imposter ([isCaught]) has until
/// [guessDeadlineAt] for one last guess.
class ImposterRevealed extends ImposterEvent {
  const ImposterRevealed({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.imposterId,
    required this.votes,
    required this.isCaught,
    this.guessDeadlineAt,
  });

  final int roundNo;
  final String imposterId;
  final Map<String, String?> votes;
  final bool isCaught;
  final DateTime? guessDeadlineAt;
}
