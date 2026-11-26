import 'package:the_game/features/battles/engine/domain/events/battle_lifecycle_events.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_socket_status.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/domain/models/server_clock.dart';
import 'package:the_game/features/battles/lobby/domain/events/lobby_events.dart';
import 'package:the_game/features/battles/lobby/domain/models/battle_room.dart';

/// What the battles session shows: the connection, the queue or room, and the battle.
/// Everything about live play for the signed-in player: the socket, matchmaking, the
/// current battle and the server clock.
class BattleSessionState {
  const BattleSessionState({
    this.connection = BattleSocketStatus.disconnected,
    this.queuedTicket,
    this.battle,
    this.clock = ServerClock.unsynchronized,
    this.lastServerError,
    this.room,
    this.roomVersion = -1,
    this.roomEndReason,
  });

  final BattleSocketStatus connection;

  /// Set while waiting in the matchmaking queue.
  final MatchmakingQueued? queuedTicket;
  final BattleState? battle;
  final ServerClock clock;

  /// The last `error` event, for example `NO_CONTENT` (no battle could start).
  final BattleServerError? lastServerError;

  /// The private room you are in (also while it plays a battle); null outside rooms.
  final BattleRoom? room;

  /// The [room]'s version from the last `room:updated`; older updates are dropped.
  final int roomVersion;

  /// Why you are no longer in a room: `REMOVED`, or the `room:closed` reason.
  final String? roomEndReason;

  bool get isQueued => queuedTicket != null;

  BattleSessionState copyWith({
    BattleSocketStatus? connection,
    MatchmakingQueued? Function()? queuedTicket,
    BattleState? Function()? battle,
    ServerClock? clock,
    BattleServerError? Function()? lastServerError,
    BattleRoom? Function()? room,
    int? roomVersion,
    String? Function()? roomEndReason,
  }) => BattleSessionState(
    connection: connection ?? this.connection,
    queuedTicket: queuedTicket == null ? this.queuedTicket : queuedTicket(),
    battle: battle == null ? this.battle : battle(),
    clock: clock ?? this.clock,
    lastServerError: lastServerError == null
        ? this.lastServerError
        : lastServerError(),
    room: room == null ? this.room : room(),
    roomVersion: roomVersion ?? this.roomVersion,
    roomEndReason: roomEndReason == null ? this.roomEndReason : roomEndReason(),
  );
}
