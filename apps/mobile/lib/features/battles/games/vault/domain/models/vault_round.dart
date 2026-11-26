import 'package:the_game/features/battles/engine/domain/models/current_round.dart';

/// An answer slot of a `VAULT` round revealed to everyone.
class VaultLeakedAnswer {
  const VaultLeakedAnswer({required this.position, required this.answer});

  final int position;
  final int answer;
}

/// A `VAULT` round (`08` §12): everyone races to submit every slot's answer; a wrong try locks only you out.
class VaultRound extends CurrentRound {
  const VaultRound({
    required int roundNo,
    required this.questions,
    required this.slotCount,
    required this.roundDeadlineAt,
    this.leakedAnswers = const [],
    this.triesByParticipant = const {},
    this.yourLockedUntil,
    this.nextLeakAt,
  }) : super(roundNo);

  final List<String> questions;
  final int slotCount;
  final DateTime roundDeadlineAt;
  final List<VaultLeakedAnswer> leakedAnswers;

  /// Wrong tries per participant: all a player ever sees of the others' tries.
  final Map<String, int> triesByParticipant;

  /// From your last wrong try's ack; the server refuses `LOCKED_OUT` until then.
  final DateTime? yourLockedUntil;
  final DateTime? nextLeakAt;

  VaultRound copyWith({
    List<VaultLeakedAnswer>? leakedAnswers,
    Map<String, int>? triesByParticipant,
    DateTime? Function()? yourLockedUntil,
    DateTime? Function()? nextLeakAt,
  }) => VaultRound(
    roundNo: roundNo,
    questions: questions,
    slotCount: slotCount,
    roundDeadlineAt: roundDeadlineAt,
    leakedAnswers: leakedAnswers ?? this.leakedAnswers,
    triesByParticipant: triesByParticipant ?? this.triesByParticipant,
    yourLockedUntil: yourLockedUntil != null
        ? yourLockedUntil()
        : this.yourLockedUntil,
    nextLeakAt: nextLeakAt != null ? nextLeakAt() : this.nextLeakAt,
  );
}
