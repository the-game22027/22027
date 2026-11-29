import 'package:the_game/core/models/entity_ref.dart';
import 'package:the_game/features/battles/engine/domain/models/current_round.dart';

enum OneTwoPhase { picking, answering, closed }

/// One return of a `ONE_TWO` rally: the name that became the ball, the pass it answered, who returned
/// it and the match that makes the link true.
class OneTwoReturn {
  const OneTwoReturn({
    required this.entity,
    required this.passType,
    required this.returnedBy,
    required this.evidence,
  });

  final EntityRef entity;
  final String passType;
  final String returnedBy;
  final String evidence;
}

/// A `ONE_TWO` rally (`08` §15): the ball goes back and forth; each right answer is the next ball.
class OneTwoRound extends CurrentRound {
  const OneTwoRound({
    required int roundNo,
    required this.seed,
    required this.ball,
    required this.passerId,
    required this.phase,
    this.offer = const [],
    this.passType,
    this.deadline,
    this.chain = const [],
    this.burned = const [],
    this.missReason,
  }) : super(roundNo);

  final EntityRef seed;

  /// The name the next answer must link to.
  final EntityRef ball;

  /// Who picks the pass type; the other player answers.
  final String passerId;
  final OneTwoPhase phase;

  /// The pass types the passer may pick, while [phase] is picking.
  final List<String> offer;

  /// The picked pass type, while [phase] is answering.
  final String? passType;

  /// The pick or answer deadline from the server; null once the rally is over.
  final DateTime? deadline;
  final List<OneTwoReturn> chain;

  /// Names said in this battle, the seeds included: naming one again loses the rally.
  final List<EntityRef> burned;

  /// `WRONG`, `BURNED` or `TIME_UP` once the receiver missed.
  final String? missReason;

  OneTwoRound copyWith({
    EntityRef? ball,
    String? passerId,
    OneTwoPhase? phase,
    List<String>? offer,
    String? Function()? passType,
    DateTime? Function()? deadline,
    List<OneTwoReturn>? chain,
    List<EntityRef>? burned,
    String? Function()? missReason,
  }) => OneTwoRound(
    roundNo: roundNo,
    seed: seed,
    ball: ball ?? this.ball,
    passerId: passerId ?? this.passerId,
    phase: phase ?? this.phase,
    offer: offer ?? this.offer,
    passType: passType != null ? passType() : this.passType,
    deadline: deadline != null ? deadline() : this.deadline,
    chain: chain ?? this.chain,
    burned: burned ?? this.burned,
    missReason: missReason != null ? missReason() : this.missReason,
  );
}
