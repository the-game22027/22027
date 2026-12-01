import 'package:the_game/features/battles/engine/domain/models/current_round.dart';

/// The room a `THREAD` player is in (`08` §17.1): 0-based, with its question (the jump question
/// while jumping) in the viewer's language and the [hop] of the answer it asks for. [letter] is
/// the hint once it is out.
class ThreadRoomView {
  const ThreadRoomView({
    required this.room,
    required this.question,
    required this.isJumping,
    this.hop,
    this.hintAt,
    this.letter,
  });

  final int room;
  final String question;
  final bool isJumping;

  /// `FIRST_SCORER`, `CAPTAIN`, … (`08` §17.4); the next room's while jumping. Null from a server
  /// older than 2026-12-01.
  final String? hop;
  final DateTime? hintAt;
  final String? letter;
}

/// A `THREAD` round (`08` §17): both players race along the same five rooms; you see only your own
/// room's question and the others' room numbers.
class ThreadRound extends CurrentRound {
  const ThreadRound({
    required int roundNo,
    required this.roomCount,
    required this.roundDeadlineAt,
    required this.jumpsLeft,
    this.yourRoom,
    this.roomsByParticipant = const {},
    this.yourLockedUntil,
    this.lockedUntilByParticipant = const {},
    this.wrongAnswersByParticipant = const {},
    this.jumpUsedBy = const {},
    this.yourJumpedFromRoom,
    this.isClosed = false,
  }) : super(roundNo);

  final int roomCount;
  final DateTime roundDeadlineAt;
  final int jumpsLeft;

  /// Your room and its question; null once you finished.
  final ThreadRoomView? yourRoom;

  /// Every player's room number (`roomCount` = finished).
  final Map<String, int> roomsByParticipant;

  /// When you may answer again after a wrong answer.
  final DateTime? yourLockedUntil;

  /// Every player's latest lockout and wrong answers this thread, from `thread:locked` (empty
  /// after a resync: the snapshot carries only your own lockout).
  final Map<String, DateTime> lockedUntilByParticipant;
  final Map<String, int> wrongAnswersByParticipant;

  /// Who asked for the jump question this thread (`thread:jumped`).
  final Set<String> jumpUsedBy;

  /// The room you jumped from with a right jump answer: it and the next room were skipped.
  final int? yourJumpedFromRoom;
  final bool isClosed;

  ThreadRound copyWith({
    int? jumpsLeft,
    ThreadRoomView? Function()? yourRoom,
    Map<String, int>? roomsByParticipant,
    DateTime? Function()? yourLockedUntil,
    Map<String, DateTime>? lockedUntilByParticipant,
    Map<String, int>? wrongAnswersByParticipant,
    Set<String>? jumpUsedBy,
    int? yourJumpedFromRoom,
  }) => ThreadRound(
    roundNo: roundNo,
    roomCount: roomCount,
    roundDeadlineAt: roundDeadlineAt,
    jumpsLeft: jumpsLeft ?? this.jumpsLeft,
    yourRoom: yourRoom != null ? yourRoom() : this.yourRoom,
    roomsByParticipant: roomsByParticipant ?? this.roomsByParticipant,
    yourLockedUntil: yourLockedUntil != null
        ? yourLockedUntil()
        : this.yourLockedUntil,
    lockedUntilByParticipant:
        lockedUntilByParticipant ?? this.lockedUntilByParticipant,
    wrongAnswersByParticipant:
        wrongAnswersByParticipant ?? this.wrongAnswersByParticipant,
    jumpUsedBy: jumpUsedBy ?? this.jumpUsedBy,
    yourJumpedFromRoom: yourJumpedFromRoom ?? this.yourJumpedFromRoom,
    isClosed: isClosed,
  );
}
