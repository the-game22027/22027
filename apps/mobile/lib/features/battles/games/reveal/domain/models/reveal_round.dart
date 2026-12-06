import 'package:the_game/core/models/entity_ref.dart';
import 'package:the_game/features/battles/engine/domain/models/current_round.dart';
import 'package:the_game/features/battles/games/reveal/domain/events/reveal_events.dart';

/// An answer as shown back by the server: a localized entity, a number for `NUMBER` rounds,
/// or the player's typed text when a wrong guess did not match a catalog entity.
class ShownAnswer {
  const ShownAnswer({this.entity, this.number, this.text});

  final EntityRef? entity;
  final num? number;
  final String? text;

  String? get displayLabel => entity?.name ?? number?.toString() ?? text;
}

/// What the round expects: a name of one kind (`PLAYER`, `CLUB`, …), typed as text, or a
/// number. Screens use it for the hint and the keyboard.
class RoundAnswerKind {
  const RoundAnswerKind(this.code);

  final String code;

  bool get expectsNumber => code == 'NUMBER';
}

/// A reveal-and-buzz round (`BUZZER`, `CAREER`, `WHO_IS_PLAYER`).
class RevealRound extends CurrentRound {
  const RevealRound({
    required int roundNo,
    required this.answerKind,
    required this.stepCount,
    this.revealedClues = const [],
    this.nextClueAt,
    this.buzzHolderParticipantId,
    this.answerDeadlineAt,
    this.lockedOutParticipantIds = const {},
    this.lastWrongAnswer,
    this.pointsIfCorrect,
  }) : super(roundNo);

  /// `null` when it is not known (a snapshot does not carry it).
  final RoundAnswerKind? answerKind;
  final int stepCount;

  /// Shown in order of arrival, in the viewer's language.
  final List<String> revealedClues;
  final DateTime? nextClueAt;
  final String? buzzHolderParticipantId;
  final DateTime? answerDeadlineAt;
  final Set<String> lockedOutParticipantIds;
  final WrongAnswerGiven? lastWrongAnswer;

  /// What a correct answer scores with the clues shown so far (server, `round:clue`).
  final int? pointsIfCorrect;

  bool get isFinalWindow => revealedClues.length >= stepCount;

  RevealRound copyWith({
    List<String>? revealedClues,
    DateTime? Function()? nextClueAt,
    String? Function()? buzzHolderParticipantId,
    DateTime? Function()? answerDeadlineAt,
    Set<String>? lockedOutParticipantIds,
    WrongAnswerGiven? lastWrongAnswer,
    int? Function()? pointsIfCorrect,
  }) => RevealRound(
    roundNo: roundNo,
    answerKind: answerKind,
    stepCount: stepCount,
    revealedClues: revealedClues ?? this.revealedClues,
    nextClueAt: nextClueAt == null ? this.nextClueAt : nextClueAt(),
    buzzHolderParticipantId: buzzHolderParticipantId == null
        ? this.buzzHolderParticipantId
        : buzzHolderParticipantId(),
    answerDeadlineAt: answerDeadlineAt == null
        ? this.answerDeadlineAt
        : answerDeadlineAt(),
    lockedOutParticipantIds:
        lockedOutParticipantIds ?? this.lockedOutParticipantIds,
    lastWrongAnswer: lastWrongAnswer ?? this.lastWrongAnswer,
    pointsIfCorrect: pointsIfCorrect == null
        ? this.pointsIfCorrect
        : pointsIfCorrect(),
  );
}
