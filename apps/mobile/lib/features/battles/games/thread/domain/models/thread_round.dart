import 'package:the_game/features/battles/engine/domain/models/current_round.dart';

/// The room a `THREAD` player is in (`08` §17.1): 0-based, with its question (the jump question
/// while jumping) in the viewer's language. [letter] is the hint once it is out.
class ThreadRoomView {
  const ThreadRoomView({
    required this.room,
    required this.question,
    required this.isJumping,
    this.hintAt,
    this.letter,
  });

  final int room;
  final String question;
  final bool isJumping;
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
  final bool isClosed;

  ThreadRound copyWith({
    int? jumpsLeft,
    ThreadRoomView? Function()? yourRoom,
    Map<String, int>? roomsByParticipant,
    DateTime? Function()? yourLockedUntil,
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
    isClosed: isClosed,
  );
}
