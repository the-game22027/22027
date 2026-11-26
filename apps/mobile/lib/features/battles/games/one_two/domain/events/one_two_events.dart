import 'package:the_game/core/models/entity_ref.dart';
import 'package:the_game/features/battles/engine/domain/events/game_round_event.dart';
import 'package:the_game/features/battles/engine/domain/models/current_round.dart';
import 'package:the_game/features/battles/engine/domain/models/round_context.dart';
import 'package:the_game/features/battles/games/one_two/domain/reducers/one_two_reducer.dart';

/// Every `ONE_TWO` event; each applies itself through [applyOneTwoEvent].
sealed class OneTwoEvent extends GameRoundEvent {
  const OneTwoEvent({required super.serverTime, super.battleId, super.seq});

  @override
  CurrentRound? applyTo(CurrentRound? round, RoundContext context) =>
      applyOneTwoEvent(round, this, context);
}

/// `round:start` of a `ONE_TWO` rally (`08` §15.1): the seed name and who passes first.
class OneTwoRoundStarted extends OneTwoEvent implements GameRoundStarted {
  const OneTwoRoundStarted({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.seed,
    required this.passerId,
  });

  final int roundNo;
  final EntityRef seed;
  final String passerId;
}

/// `oneTwo:offer`: the pass types the passer may pick for the next pass. Pass types are codes the
/// app translates: `FACED_IN_FINAL`, `FACED_IN_KNOCKOUT`, `SCORED_IN_SAME_MATCH`, `ASSIST_GIVEN`,
/// `ASSIST_RECEIVED`, `SCORED_AGAINST`, `CONCEDED_TO` (`08` §15.4). Answer counts are never sent.
class OneTwoOffered extends OneTwoEvent {
  const OneTwoOffered({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.ball,
    required this.passerId,
    required this.passTypes,
    required this.pickDeadlineAt,
  });

  final int roundNo;

  /// The name the receiver must link to: the seed, then each returned answer.
  final EntityRef ball;
  final String passerId;
  final List<String> passTypes;
  final DateTime pickDeadlineAt;
}

/// `oneTwo:passed`: the passer picked (or the server picked at the deadline, [isRandom]).
class OneTwoPassed extends OneTwoEvent {
  const OneTwoPassed({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.passType,
    required this.receiverId,
    required this.answerDeadlineAt,
    required this.isRandom,
  });

  final int roundNo;
  final String passType;
  final String receiverId;
  final DateTime answerDeadlineAt;
  final bool isRandom;
}

/// `oneTwo:returned`: a right answer; it is the next ball and its sender passes next.
class OneTwoReturned extends OneTwoEvent {
  const OneTwoReturned({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.entity,
    required this.passType,
    required this.evidence,
    required this.participantId,
  });

  final int roundNo;
  final EntityRef entity;
  final String passType;

  /// The match that makes the link true, in the viewer's language.
  final String evidence;

  /// Who returned it: the new passer.
  final String participantId;
}

/// `oneTwo:missed`: the receiver lost the rally. [reason] is `WRONG`, `BURNED` or `TIME_UP`.
class OneTwoMissed extends OneTwoEvent {
  const OneTwoMissed({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.participantId,
    required this.reason,
    this.entity,
  });

  final int roundNo;
  final String participantId;
  final String reason;

  /// What the typed text matched, when the server shows wrong answers; never the text itself.
  final EntityRef? entity;
}
