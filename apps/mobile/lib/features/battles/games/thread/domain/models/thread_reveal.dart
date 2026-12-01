import 'package:the_game/core/json/entity_ref_reader.dart';
import 'package:the_game/core/json/json_object_reader.dart';
import 'package:the_game/core/models/entity_ref.dart';
import 'package:the_game/features/battles/engine/domain/events/battle_flow_events.dart';

/// One room of a finished thread as the server reveals it (`08` §17.3): its hop, its question
/// in the viewer's language and its one answer.
class ThreadRevealRoom {
  const ThreadRevealRoom({
    required this.room,
    required this.hop,
    required this.question,
    this.answer,
  });

  final int room;

  /// `FINAL_WINNER`, `FIRST_SCORER`, … (`08` §17.4).
  final String hop;
  final String question;
  final EntityRef? answer;
}

/// The reveal of a `THREAD` round: the whole thread and the room each player reached
/// (`roomCount` = they finished it).
class ThreadReveal {
  const ThreadReveal({
    required this.roundNo,
    required this.questionId,
    required this.rooms,
    required this.reachedByParticipant,
    required this.winnerIds,
  });

  final int roundNo;
  final String questionId;
  final List<ThreadRevealRoom> rooms;
  final Map<String, int> reachedByParticipant;

  /// Empty on a draw (the same room when time ran out).
  final List<String> winnerIds;

  int get roomCount => rooms.length;

  int findRoomReachedBy(String participantId) =>
      reachedByParticipant[participantId] ?? 0;

  /// Whether the winner got to the end of the thread, rather than being higher when time ran out.
  bool get wasFinished =>
      winnerIds.any((id) => findRoomReachedBy(id) >= roomCount);
}

/// Reads the reveal of a `THREAD` round, or null for another game's reveal (no `reached`).
ThreadReveal? tryReadThreadReveal(RoundEnded ended) {
  if (!ended.reveal.containsKey('reached') ||
      !ended.reveal.containsKey('rooms')) {
    return null;
  }
  final reveal = JsonObjectReader(ended.reveal, 'thread reveal');
  return ThreadReveal(
    roundNo: ended.roundNo,
    questionId: ended.questionId,
    rooms: [
      for (final room in reveal.readObjectList('rooms'))
        ThreadRevealRoom(
          room: room.readInt('room'),
          hop: room.readString('hop'),
          question: room.readString('question'),
          answer: switch (room.readOptionalObject('answer')) {
            final answer? => readEntityRef(answer),
            null => null,
          },
        ),
    ],
    reachedByParticipant: readIntMap(reveal.readObject('reached')),
    winnerIds: ended.winnerParticipantIds,
  );
}
