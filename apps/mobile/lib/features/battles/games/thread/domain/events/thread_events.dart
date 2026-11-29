import 'package:the_game/core/models/entity_ref.dart';
import 'package:the_game/features/battles/engine/domain/events/game_round_event.dart';
import 'package:the_game/features/battles/engine/domain/models/current_round.dart';
import 'package:the_game/features/battles/engine/domain/models/round_context.dart';
import 'package:the_game/features/battles/games/thread/domain/models/thread_round.dart';
import 'package:the_game/features/battles/games/thread/domain/reducers/thread_reducer.dart';

/// Every `THREAD` event; each applies itself through [applyThreadEvent].
sealed class ThreadEvent extends GameRoundEvent {
  const ThreadEvent({required super.serverTime, super.battleId, super.seq});

  @override
  CurrentRound? applyTo(CurrentRound? round, RoundContext context) =>
      applyThreadEvent(round, this, context);
}

/// `round:start` of a `THREAD` (`08` §17.1): both players start in room 0.
class ThreadRoundStarted extends ThreadEvent implements GameRoundStarted {
  const ThreadRoundStarted({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.roomCount,
    required this.room,
    required this.roundDeadlineAt,
    required this.jumpsLeft,
  });

  final int roundNo;
  final int roomCount;
  final ThreadRoomView room;
  final DateTime roundDeadlineAt;
  final int jumpsLeft;
}

/// `thread:progress`: a right answer moved [participantId] to [room] (`roomCount` = finished).
/// Only the mover gets [question], their new room.
class ThreadProgressed extends ThreadEvent {
  const ThreadProgressed({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.participantId,
    required this.room,
    required this.hasJumped,
    this.question,
  });

  final int roundNo;
  final String participantId;
  final int room;
  final bool hasJumped;
  final ThreadRoomView? question;
}

/// `thread:locked`: a wrong answer; [participantId] may answer again at [lockedUntil].
class ThreadLockedOut extends ThreadEvent {
  const ThreadLockedOut({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.participantId,
    required this.lockedUntil,
    this.entity,
    this.question,
  });

  final int roundNo;
  final String participantId;
  final DateTime lockedUntil;

  /// What the text matched, only when the server shows wrong answers (off by default, DEC-86).
  final EntityRef? entity;

  /// Only to the locked player: the question now on their screen (after a wrong jump answer, the
  /// room's own question with the room's own hint).
  final ThreadRoomView? question;
}

/// `thread:jumped`: [participantId] asked for the jump question of [room].
class ThreadJumped extends ThreadEvent {
  const ThreadJumped({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.participantId,
    required this.room,
    this.question,
  });

  final int roundNo;
  final String participantId;
  final int room;

  /// Only to the jumper: the jump question, with its own hint clock (no letter yet).
  final ThreadRoomView? question;
}

/// `thread:hint`: [participantId] was stuck in [room]; only they get [letter].
class ThreadHinted extends ThreadEvent {
  const ThreadHinted({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.participantId,
    required this.room,
    this.letter,
  });

  final int roundNo;
  final String participantId;
  final int room;
  final String? letter;
}
