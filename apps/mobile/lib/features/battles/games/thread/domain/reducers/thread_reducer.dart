import 'package:the_game/features/battles/engine/domain/models/current_round.dart';
import 'package:the_game/features/battles/engine/domain/models/round_context.dart';
import 'package:the_game/features/battles/games/thread/domain/events/thread_events.dart';
import 'package:the_game/features/battles/games/thread/domain/models/thread_round.dart';

/// The `THREAD` round after [event] (`08 §17`): pure, from server events only.
CurrentRound? applyThreadEvent(
  CurrentRound? round,
  ThreadEvent event,
  RoundContext context,
) {
  switch (event) {
    case ThreadRoundStarted():
      return ThreadRound(
        roundNo: event.roundNo,
        roomCount: event.roomCount,
        roundDeadlineAt: event.roundDeadlineAt,
        jumpsLeft: event.jumpsLeft,
        yourRoom: event.room,
        roomsByParticipant: {
          for (final participantId in context.participantIds) participantId: 0,
        },
      );
    case ThreadProgressed() when round is ThreadRound:
      final isYou = event.participantId == context.youParticipantId;
      return round.copyWith(
        roomsByParticipant: {
          ...round.roomsByParticipant,
          event.participantId: event.room,
        },
        yourRoom: isYou ? () => event.question : null,
        yourLockedUntil: isYou ? () => null : null,
      );
    case ThreadLockedOut() when round is ThreadRound:
      if (event.participantId != context.youParticipantId) return round;
      // The server sends the question now on your screen: after a wrong jump answer, the room's own
      // question with the room's own hint, never the jump question's letter.
      final question = event.question;
      return round.copyWith(
        yourLockedUntil: () => event.lockedUntil,
        yourRoom: question == null ? null : () => question,
      );
    case ThreadJumped() when round is ThreadRound:
      if (event.participantId != context.youParticipantId) return round;
      // The jump question is a new question: its own hint clock, no letter yet.
      final question = event.question;
      return round.copyWith(
        jumpsLeft: round.jumpsLeft - 1,
        yourRoom: question == null ? null : () => question,
      );
    case ThreadHinted() when round is ThreadRound:
      final yourRoom = round.yourRoom;
      if (event.participantId != context.youParticipantId || yourRoom == null) {
        return round;
      }
      return round.copyWith(
        yourRoom: () => ThreadRoomView(
          room: yourRoom.room,
          question: yourRoom.question,
          isJumping: yourRoom.isJumping,
          letter: event.letter,
        ),
      );
    default:
      return round;
  }
}
