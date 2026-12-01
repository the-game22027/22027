/// Rock-paper-scissors decides who moves first (`08` §9.1, ADR-0023).
library;

/// A rock-paper-scissors throw (`08` §9.1).
enum RockPaperScissorsChoice { rock, paper, scissors, unknown }

RockPaperScissorsChoice findRockPaperScissorsChoiceByCode(String code) =>
    switch (code) {
      'ROCK' => RockPaperScissorsChoice.rock,
      'PAPER' => RockPaperScissorsChoice.paper,
      'SCISSORS' => RockPaperScissorsChoice.scissors,
      _ => RockPaperScissorsChoice.unknown,
    };

String findRockPaperScissorsCode(RockPaperScissorsChoice choice) =>
    switch (choice) {
      RockPaperScissorsChoice.rock => 'ROCK',
      RockPaperScissorsChoice.paper => 'PAPER',
      RockPaperScissorsChoice.scissors => 'SCISSORS',
      RockPaperScissorsChoice.unknown => throw ArgumentError(
        'unknown choice has no code',
      ),
    };

class RockPaperScissorsPick {
  const RockPaperScissorsPick({
    required this.participantId,
    required this.choice,
    required this.wasPickedByServer,
  });

  final String participantId;
  final RockPaperScissorsChoice choice;

  /// The player did not pick in time, so the server picked (`auto`).
  final bool wasPickedByServer;
}

/// One finished rock-paper-scissors attempt.
class RockPaperScissorsAttemptResult {
  const RockPaperScissorsAttemptResult({
    required this.attempt,
    required this.picks,
    this.winnerId,
  });

  final int attempt;
  final List<RockPaperScissorsPick> picks;

  /// Null for a tie.
  final String? winnerId;
}

/// The rock-paper-scissors duel as the server revealed it.
class FirstMoverDuel {
  const FirstMoverDuel({
    required this.attempt,
    this.pickDeadlineAt,
    this.hasPicked = false,
    this.myChoice,
    this.results = const [],
  });

  final int attempt;

  /// Null between a result and the next attempt.
  final DateTime? pickDeadlineAt;

  /// The server took this player's pick for [attempt].
  final bool hasPicked;

  /// What this player threw in [attempt], once the server took it.
  final RockPaperScissorsChoice? myChoice;

  /// Finished attempts, ties included, oldest first.
  final List<RockPaperScissorsAttemptResult> results;

  FirstMoverDuel copyWith({
    DateTime? Function()? pickDeadlineAt,
    bool? hasPicked,
    RockPaperScissorsChoice? myChoice,
    List<RockPaperScissorsAttemptResult>? results,
  }) => FirstMoverDuel(
    attempt: attempt,
    pickDeadlineAt: pickDeadlineAt == null
        ? this.pickDeadlineAt
        : pickDeadlineAt(),
    hasPicked: hasPicked ?? this.hasPicked,
    myChoice: myChoice ?? this.myChoice,
    results: results ?? this.results,
  );
}
