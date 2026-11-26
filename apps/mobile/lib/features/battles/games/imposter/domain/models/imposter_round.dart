import 'package:the_game/core/models/entity_ref.dart';
import 'package:the_game/features/battles/engine/domain/models/current_round.dart';

/// One clue of an `IMPOSTER` round (`08` §18.2): [text] is null when the player missed their turn.
class ImposterClue {
  const ImposterClue({
    required this.participantId,
    required this.clueRound,
    this.text,
  });

  final String participantId;

  /// 1-based.
  final int clueRound;
  final String? text;
}

/// Whose clue it is and by when (`imposter:turn`, `08` §18.4).
class ImposterTurnView {
  const ImposterTurnView({
    required this.participantId,
    required this.clueRound,
    required this.clueDeadlineAt,
  });

  final String participantId;
  final int clueRound;
  final DateTime clueDeadlineAt;
}

enum ImposterPhase { clues, voting, guessing, closed }

/// An `IMPOSTER` round (`08` §18): clues in turn, a hidden vote, then a caught imposter's last guess.
/// [secret] is null for the imposter and is never inferred: the server never sends it to them.
class ImposterRound extends CurrentRound {
  const ImposterRound({
    required int roundNo,
    required this.order,
    required this.clueRounds,
    required this.maxClueLength,
    required this.isImposter,
    this.secret,
    this.phase = ImposterPhase.clues,
    this.turn,
    this.clues = const [],
    this.votedParticipantIds = const [],
    this.yourVote,
    this.voteDeadlineAt,
    this.imposterId,
    this.votes,
    this.isCaught,
    this.guessDeadlineAt,
  }) : super(roundNo);

  final List<String> order;
  final int clueRounds;
  final int maxClueLength;
  final bool isImposter;
  final EntityRef? secret;
  final ImposterPhase phase;

  /// Whose clue it is; null outside the clue phase.
  final ImposterTurnView? turn;
  final List<ImposterClue> clues;

  /// Who has voted, not for whom: that stays hidden until the reveal.
  final List<String> votedParticipantIds;

  /// Your own vote: set when the server accepts your `imposter:vote`, and from a snapshot after a
  /// reconnect. The server tells nobody else's before the reveal.
  final String? yourVote;
  final DateTime? voteDeadlineAt;

  /// From the reveal on.
  final String? imposterId;

  /// Voter to the player they voted for (`null`: no vote), from the reveal on.
  final Map<String, String?>? votes;
  final bool? isCaught;

  /// When a caught imposter's last guess closes.
  final DateTime? guessDeadlineAt;

  ImposterRound copyWith({
    ImposterPhase? phase,
    ImposterTurnView? Function()? turn,
    List<ImposterClue>? clues,
    List<String>? votedParticipantIds,
    String? Function()? yourVote,
    DateTime? voteDeadlineAt,
    String? imposterId,
    Map<String, String?>? votes,
    bool? isCaught,
    DateTime? Function()? guessDeadlineAt,
  }) => ImposterRound(
    roundNo: roundNo,
    order: order,
    clueRounds: clueRounds,
    maxClueLength: maxClueLength,
    isImposter: isImposter,
    secret: secret,
    phase: phase ?? this.phase,
    turn: turn != null ? turn() : this.turn,
    clues: clues ?? this.clues,
    votedParticipantIds: votedParticipantIds ?? this.votedParticipantIds,
    yourVote: yourVote != null ? yourVote() : this.yourVote,
    voteDeadlineAt: voteDeadlineAt ?? this.voteDeadlineAt,
    imposterId: imposterId ?? this.imposterId,
    votes: votes ?? this.votes,
    isCaught: isCaught ?? this.isCaught,
    guessDeadlineAt: guessDeadlineAt != null
        ? guessDeadlineAt()
        : this.guessDeadlineAt,
  );
}
