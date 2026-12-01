// The private room as two phones see it (PO, 2026-11-30): the socket is opened by the app's own
// foreground provider, never by hand, then an invite arrives as an event, the host hears the
// guest join and leave without a refresh, the start reaches both, and a host who closes the room
// sends the guest out. Needs published VAULT rounds. Run by hand, see README.md.
@Tags(['live'])
library;

import 'dart:async';

import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/features/battles/engine/presentation/view_models/foreground_battle_socket.dart';
import 'package:the_game/features/battles/lobby/presentation/view_models/room_invites_view_model.dart';
import 'package:the_game/features/social/social_providers.dart';

import 'live_backend.dart';
import 'support/battle_session_waits.dart';
import 'support/game_types.dart';

void main() {
  setUpAll(stopUnlessLiveBackendIsReachable);

  test('invite, join, leave and start reach the other phone at once', () async {
    final (host, guest) = await _openTwoPhones();
    await _makeFriends(host, guest);
    final room = await _hostRoom(host);
    final guestInvites = guest.container.listen(
      roomInvitesViewModelProvider,
      (_, _) {},
    );
    addTearDown(guestInvites.close);
    await guest.read(roomInvitesViewModelProvider.future);

    await host.read(battleSessionProvider.notifier).inviteFriends([
      guest.userId,
    ]);
    final invites = await _waitFor(
      guest,
      roomInvitesViewModelProvider,
      (invites) => (invites.value ?? const []).isNotEmpty,
    );
    final invite = invites.value!.single;
    expect(invite.code, room.code);

    await guest
        .read(roomInvitesViewModelProvider.notifier)
        .acceptInvite(invite);
    await _waitForMembers(host, 2);

    await guest.read(battleSessionProvider.notifier).leaveRoom(guest.userId);
    await _waitForMembers(host, 1);

    await guest.read(battleSessionProvider.notifier).joinRoom(room.code);
    await _waitForMembers(host, 2);

    await host.read(battleSessionProvider.notifier).startRoomBattle();
    for (final phone in [host, guest]) {
      await waitForBattleSession(phone, (session) => session.battle != null);
    }
    await guest.read(battleSessionProvider.notifier).forfeitBattle();
  });

  test('a host who closes the room sends the guest out', () async {
    final (host, guest) = await _openTwoPhones();
    final room = await _hostRoom(host);
    await guest.read(battleSessionProvider.notifier).joinRoom(room.code);
    await _waitForMembers(host, 2);

    await host.read(battleSessionProvider.notifier).closeRoom();

    final session = await waitForBattleSession(
      guest,
      (session) => session.room == null,
    );
    expect(session.roomEndReason, 'HOST_CLOSED');
  });
}

/// Two fresh accounts, each on its own phone, with the socket opened as the app opens it.
Future<(LivePlayer, LivePlayer)> _openTwoPhones() async {
  final phones = [
    await signInFreshLivePlayer('lobby-host'),
    await signInFreshLivePlayer('lobby-guest'),
  ];
  for (final phone in phones) {
    final keeper = phone.container.listen(
      foregroundBattleSocketProvider,
      (_, _) {},
    );
    addTearDown(keeper.close);
    await waitForBattleSession(
      phone,
      (session) => session.connection == BattleSocketStatus.connected,
    );
  }
  return (phones[0], phones[1]);
}

Future<void> _makeFriends(LivePlayer host, LivePlayer guest) async {
  final request = await host
      .read(friendsRepositoryProvider)
      .sendFriendRequest(guest.userId);
  await guest.read(friendsRepositoryProvider).acceptFriendRequest(request.id);
}

Future<BattleRoom> _hostRoom(LivePlayer host) async {
  final session = host.read(battleSessionProvider.notifier);
  final room = await session.createRoom(GameType.vault);
  addTearDown(() async {
    try {
      await session.closeRoom();
    } on Object {
      // Already closed by the test, or back in the lobby after its battle: nothing to clean.
    }
  });
  await session.updateRoom(
    segments: const [
      RoomSegmentChoice(gameType: GameType.vault, roundCount: 1),
    ],
  );
  return room;
}

Future<void> _waitForMembers(LivePlayer phone, int count) =>
    waitForBattleSession(
      phone,
      (session) => session.room?.members.length == count,
      timeout: const Duration(seconds: 10),
    );

/// Waits until [provider] on [phone] satisfies [isReached].
Future<T> _waitFor<T>(
  LivePlayer phone,
  ProviderListenable<T> provider,
  bool Function(T value) isReached,
) {
  final current = phone.read(provider);
  if (isReached(current)) return Future.value(current);
  final reached = Completer<T>();
  final subscription = phone.container.listen(provider, (_, value) {
    if (isReached(value) && !reached.isCompleted) reached.complete(value);
  });
  return reached.future
      .timeout(
        const Duration(seconds: 10),
        onTimeout: () => fail('$provider did not reach the expected state'),
      )
      .whenComplete(subscription.close);
}
