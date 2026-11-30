import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/core/session/current_user_id.dart';
import 'package:the_game/core/session/fresh_access_token.dart';
import 'package:the_game/features/battles/battles_providers.dart';
import 'package:the_game/features/battles/engine/domain/events/battle_lifecycle_events.dart';
import 'package:the_game/features/battles/engine/domain/events/battle_server_event.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_socket_status.dart';
import 'package:the_game/features/battles/engine/domain/models/current_round.dart';
import 'package:the_game/features/battles/engine/domain/ports/round_command_sender.dart';
import 'package:the_game/features/battles/engine/domain/reducers/battle_reducer.dart';
import 'package:the_game/features/battles/engine/presentation/view_models/battle_lifecycle_commands.dart';
import 'package:the_game/features/battles/engine/presentation/view_models/battle_session_state.dart';
import 'package:the_game/features/battles/engine/presentation/view_models/server_clock_sync.dart';
import 'package:the_game/features/battles/engine/presentation/view_models/session_command_sending.dart';
import 'package:the_game/features/battles/lobby/domain/events/lobby_events.dart';
import 'package:the_game/features/battles/lobby/presentation/view_models/lobby_commands.dart';

/// The use cases of live play (ADR-0028: its parts live in their mixins). Commands return the
/// server's ack: the server decides (a buzz can be `BUZZ_TAKEN`), and the result of an answer
/// arrives as an event.
class BattleSessionViewModel extends Notifier<BattleSessionState>
    with
        SessionCommandSending,
        ServerClockSync,
        LobbyCommands,
        BattleLifecycleCommands
    implements RoundCommandSender {
  bool _hasRetriedRefusedHandshake = false;

  @override
  BattleSessionState build() {
    final connection = ref.watch(battleSocketConnectionProvider);
    final eventSubscription = connection.events.listen(_handleServerEvent);
    final statusSubscription = connection.statuses.listen(_handleStatusChange);
    ref.onDispose(() {
      unawaited(eventSubscription.cancel());
      unawaited(statusSubscription.cancel());
    });
    return BattleSessionState(connection: connection.status);
  }

  void connect() {
    _hasRetriedRefusedHandshake = false;
    socketConnection.connect();
  }

  void disconnect() => socketConnection.disconnect();

  /// The player gives up a running battle for good (last place, DEC-33) and is out of it at
  /// once. In a room the player also leaves the room, which forfeits the battle on the server and
  /// hands the host to the next member; against a random opponent it is the battle's own forfeit.
  Future<void> leaveRunningBattle() async {
    final battle = state.battle;
    if (battle == null || battle.isFinished) return;
    final myUserId = ref.read(currentUserIdProvider).value;
    if (battle.isRoomBattle && state.room != null && myUserId != null) {
      await leaveRoom(myUserId);
    } else {
      await forfeitBattle();
    }
    if (!ref.mounted) return;
    state = state.copyWith(battle: () => null);
  }

  @override
  String get youParticipantId => state.battle?.youParticipantId ?? '';

  @override
  CurrentRound? get currentRound => state.battle?.currentRound;

  @override
  void replaceCurrentRound(CurrentRound round) {
    final battle = state.battle;
    if (!ref.mounted || battle == null) return;
    state = state.copyWith(
      battle: () => battle.copyWith(currentRound: () => round),
    );
  }

  void _handleServerEvent(BattleServerEvent event) {
    switch (event) {
      case MatchmakingQueued():
        state = state.copyWith(
          queuedTicket: () => event,
          lastServerError: () => null,
        );
      case MatchmakingTimedOut():
        state = state.copyWith(queuedTicket: () => null);
      case BattleServerError():
        // NO_CONTENT and SERVER_ERROR release the queue on the server.
        state = state.copyWith(
          queuedTicket: () => null,
          lastServerError: () => event,
        );
      case RoomUpdated():
        if (state.room?.id == event.roomId &&
            event.version <= state.roomVersion) {
          return;
        }
        state = state.copyWith(
          room: () => event.room,
          roomVersion: event.version,
          roomEndReason: () => null,
        );
      case RoomRemoved() when state.room?.id == event.roomId:
        state = state.copyWith(
          room: () => null,
          roomVersion: -1,
          roomEndReason: () => 'REMOVED',
        );
      case RoomClosed() when state.room?.id == event.roomId:
        // The host who closed it is told nothing: it is their own doing.
        final isMyRoom =
            state.room?.host.id == ref.read(currentUserIdProvider).value;
        state = state.copyWith(
          room: () => null,
          roomVersion: -1,
          roomEndReason: () => isMyRoom ? 'CLOSED_BY_YOU' : event.reason,
        );
      case RoomRemoved() || RoomClosed():
        return;
      case BattleFound():
        state = state.copyWith(
          queuedTicket: () => null,
          battle: () => createBattleStateFromFound(event),
        );
      default:
        final battle = state.battle;
        if (battle == null) return;
        final next = applyBattleEvent(battle, event);
        if (identical(next, battle)) return;
        state = state.copyWith(battle: () => next);
        if (next.needsResync && !battle.needsResync) {
          unawaited(resynchronizeBattle());
        }
    }
  }

  Future<void> _handleStatusChange(BattleSocketStatus status) async {
    state = state.copyWith(connection: status);
    switch (status) {
      case BattleSocketStatus.connected:
        _hasRetriedRefusedHandshake = false;
        await synchronizeServerClock();
        // Lobby changes made while this socket was down (a friend joined, the host left) are
        // not sent again: read the room as it is now.
        if (state.room != null) await resynchronizeRoom();
        final battle = state.battle;
        if (battle != null && !battle.isFinished) {
          await resynchronizeBattle();
        }
      case BattleSocketStatus.refused:
        // Usually an expired access token: refresh it the app's one way, then try once more.
        if (_hasRetriedRefusedHandshake) return;
        _hasRetriedRefusedHandshake = true;
        final token = await obtainFreshAccessToken(ref);
        if (token != null && ref.mounted) socketConnection.connect();
      case BattleSocketStatus.disconnected:
      case BattleSocketStatus.connecting:
        break;
    }
  }
}

final battleSessionProvider =
    NotifierProvider<BattleSessionViewModel, BattleSessionState>(
      BattleSessionViewModel.new,
    );
