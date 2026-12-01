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
        yourJumpedFromRoom: isYou && event.hasJumped ? event.room - 2 : null,
      );
    case ThreadLockedOut() when round is ThreadRound:
      final counted = round.copyWith(
        lockedUntilByParticipant: {
          ...round.lockedUntilByParticipant,
          event.participantId: event.lockedUntil,
        },
        wrongAnswersByParticipant: {
          ...round.wrongAnswersByParticipant,
          event.participantId:
              (round.wrongAnswersByParticipant[event.participantId] ?? 0) + 1,
        },
      );
      if (event.participantId != context.youParticipantId) return counted;
      // The server sends the question now on your screen: after a wrong jump answer, the room's own
      // question with the room's own hint, never the jump question's letter.
      final question = event.question;
      return counted.copyWith(
        yourLockedUntil: () => event.lockedUntil,
        yourRoom: question == null ? null : () => question,
      );
    case ThreadJumped() when round is ThreadRound:
      final marked = round.copyWith(
        jumpUsedBy: {...round.jumpUsedBy, event.participantId},
      );
      if (event.participantId != context.youParticipantId) return marked;
      // The jump question is a new question: its own hint clock, no letter yet.
      final question = event.question;
      return marked.copyWith(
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
          hop: yourRoom.hop,
          letter: event.letter,
        ),
      );
    default:
      return round;
  }
}
