import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/features/battles/battles_providers.dart';
import 'package:the_game/features/battles/engine/domain/events/battle_server_event.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_socket_status.dart';
import 'package:the_game/features/battles/engine/presentation/view_models/battle_session_view_model.dart';
import 'package:the_game/features/battles/lobby/domain/events/lobby_events.dart';
import 'package:the_game/features/battles/lobby/domain/models/battle_room.dart';
import 'package:the_game/features/battles/lobby/domain/models/room_invite.dart';

/// Invites waiting for you (`03` §3.6), newest first: loaded from the server, then kept fresh
/// by `room:invite` and `room:invite-cancelled`. A screen hides the ones past their
/// `expiresAt` with the server clock (`RoomInvite.hasExpiredAt`).
class RoomInvitesViewModel extends AsyncNotifier<List<RoomInvite>> {
  @override
  Future<List<RoomInvite>> build() {
    final connection = ref.watch(battleSocketConnectionProvider);
    final subscription = connection.events.listen(_handleServerEvent);
    // An invite sent while the socket was down never arrives as an event: load them again.
    final reconnects = connection.statuses
        .where((status) => status == BattleSocketStatus.connected)
        .skip(connection.status == BattleSocketStatus.connected ? 0 : 1)
        .listen((_) => ref.invalidateSelf());
    ref.onDispose(() {
      unawaited(subscription.cancel());
      unawaited(reconnects.cancel());
    });
    return ref.read(roomInvitesRepositoryProvider).fetchWaitingInvites();
  }

  /// Joins the invite's room; refusals (`ROOM_FULL`, `PLAYER_BUSY`, …) throw an `AppError`.
  Future<BattleRoom> acceptInvite(RoomInvite invite) async {
    final room = await ref
        .read(battleSessionProvider.notifier)
        .joinRoom(invite.code);
    _removeInvite(invite.inviteId);
    return room;
  }

  /// The friend is not told.
  Future<void> declineInvite(RoomInvite invite) async {
    await ref
        .read(roomInvitesRepositoryProvider)
        .declineInvite(invite.inviteId);
    _removeInvite(invite.inviteId);
  }

  void _handleServerEvent(BattleServerEvent event) {
    // Before the first load the event is dropped: the load already includes the invite.
    final invites = state.value;
    if (invites == null || !ref.mounted) return;
    switch (event) {
      case RoomInviteReceived(:final invite):
        state = AsyncData([
          invite,
          ...invites.where((other) => other.inviteId != invite.inviteId),
        ]);
      case RoomInviteCancelled(:final inviteId):
        _removeInvite(inviteId);
    }
  }

  void _removeInvite(String inviteId) {
    final invites = state.value;
    if (invites == null || !ref.mounted) return;
    state = AsyncData([
      for (final invite in invites)
        if (invite.inviteId != inviteId) invite,
    ]);
  }
}

final roomInvitesViewModelProvider =
    AsyncNotifierProvider<RoomInvitesViewModel, List<RoomInvite>>(
      RoomInvitesViewModel.new,
    );
