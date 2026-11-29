import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/features/battles/lobby/domain/models/room_invite.dart';
import 'package:the_game/features/battles/lobby/presentation/view_models/room_invites_view_model.dart';

import '../../../helpers/fake_http_adapter.dart';
import '../support/battle_session_harness.dart';
import '../support/battle_types.dart';
import 'lobby_fixtures.dart';

void main() {
  late BattleSessionHarness harness;

  setUp(() => harness = BattleSessionHarness());

  test(
    'waiting invites load, then room:invite adds one and room:invite-cancelled ends it',
    () async {
      harness.adapter = FakeHttpAdapter(
        (request) => request.path.endsWith('/me/room-invites')
            ? jsonResponse({
                'items': [inviteJson()],
              })
            : jsonResponse(meJson),
      );
      final container = await harness.createContainer();

      final loaded = await container.read(roomInvitesViewModelProvider.future);
      expect(loaded.single.inviter.displayName, 'Alice');
      expect(loaded.single.segments.single.gameType, GameType.vault);
      expect(
        loaded.single.hasExpiredAt(DateTime.utc(2026, 11, 12, 10, 15)),
        isTrue,
      );

      harness.socket.receive(
        'room:invite',
        roomEnvelope('room:invite', 1, {'invite': inviteJson(inviteId: 'i-2')}),
      );
      await pumpEventQueue();
      final ids = container
          .read(roomInvitesViewModelProvider)
          .value!
          .map((invite) => invite.inviteId);
      expect(ids, ['i-2', 'i-1']);

      harness.socket.receive(
        'room:invite-cancelled',
        roomEnvelope('room:invite-cancelled', 1, {'inviteId': 'i-1'}),
      );
      await pumpEventQueue();
      final left = container
          .read(roomInvitesViewModelProvider)
          .value!
          .map((invite) => invite.inviteId);
      expect(left, ['i-2']);
    },
  );

  test(
    'declining sends DELETE and drops the invite; accepting joins its room',
    () async {
      harness.adapter = FakeHttpAdapter(
        (request) => switch (request.path) {
          final path when path.endsWith('/me/room-invites') => jsonResponse({
            'items': [inviteJson(), inviteJson(inviteId: 'i-2')],
          }),
          final path when path.contains('/me/room-invites/') => jsonResponse(
            null,
            status: 204,
          ),
          final path when path.endsWith('/battle-rooms/join') => jsonResponse(
            roomJson(),
          ),
          _ => jsonResponse(meJson),
        },
      );
      final container = await harness.createContainer();
      final invites = await container.read(roomInvitesViewModelProvider.future);
      final viewModel = container.read(roomInvitesViewModelProvider.notifier);

      await viewModel.declineInvite(invites.first);
      expect(harness.adapter.sentRequests.last.method, 'DELETE');
      expect(
        harness.adapter.sentRequests.last.path,
        endsWith('/me/room-invites/i-1'),
      );

      final room = await viewModel.acceptInvite(invites.last);
      expect(room.code, 'K7M2QX');
      expect(container.read(battleSessionProvider).room?.id, 'r-1');
      expect(container.read(roomInvitesViewModelProvider).value, isEmpty);
    },
  );

  test('a member invites friends and reads one outcome per friend', () async {
    harness.adapter = FakeHttpAdapter(
      (request) => request.path.endsWith('/invites')
          ? jsonResponse({
              'results': [
                {'userId': 'u-2', 'result': 'INVITED'},
                {'userId': 'u-3', 'result': 'NOT_AVAILABLE'},
              ],
            })
          : jsonResponse(roomJson(), status: 201),
    );
    final container = await harness.createContainer();
    final controller = harness.controllerOf(container);
    await controller.createRoom(GameType.vault);

    final outcomes = await controller.inviteFriends(['u-2', 'u-3']);
    expect(
      harness.adapter.sentRequests.last.path,
      endsWith('/battle-rooms/r-1/invites'),
    );
    expect(outcomes.map((outcome) => outcome.result), [
      InviteResult.invited,
      InviteResult.notAvailable,
    ]);
  });
}
