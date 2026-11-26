import 'package:the_game/core/json/json_object_reader.dart';
import 'package:the_game/features/battles/engine/domain/models/current_round.dart';
import 'package:the_game/features/battles/engine/domain/models/round_context.dart';
import 'package:the_game/features/battles/games/thread/data/parsers/thread_parser.dart';
import 'package:the_game/features/battles/games/thread/domain/models/thread_round.dart';

/// The server sends the room count before the thread starts, then your room and everyone's progress.
ThreadRound readThreadSnapshotRound(
  JsonObjectReader round,
  CurrentRound? previous,
  RoundContext context,
) {
  final hasStarted = round.json.containsKey('rooms');
  return ThreadRound(
    roundNo: round.readInt('roundNo'),
    roomCount: round.readInt('roomCount'),
    roundDeadlineAt:
        round.readOptionalTimestamp('roundDeadlineAt') ??
        DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
    jumpsLeft: round.readOptionalInt('jumpsLeft') ?? 0,
    yourRoom: readThreadRoomView(round.readOptionalObject('room')),
    roomsByParticipant: hasStarted
        ? readIntMap(round.readObject('rooms'))
        : const {},
    yourLockedUntil: round.readOptionalTimestamp('lockedUntil'),
    isClosed: round.readOptionalString('phase') == 'CLOSED',
  );
}
