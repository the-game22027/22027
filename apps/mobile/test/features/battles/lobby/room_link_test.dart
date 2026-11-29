import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/battles/lobby/domain/models/room_link.dart';
import 'package:the_game/features/battles/lobby/presentation/view_models/room_link_view_model.dart';

import '../../../helpers/fake_http_adapter.dart';
import '../../../helpers/test_overrides.dart';
import '../support/battle_session_harness.dart';
import '../support/battle_types.dart';
import 'lobby_fixtures.dart';

void main() {
  group('the code in a room link', () {
    test('is read from /r/<code> in any case, with or without a slash', () {
      final link = Uri.parse('https://the-game22027.github.io/r/k7m2qx/');
      expect(findRoomCodeInLink(link), 'K7M2QX');
      expect(findRoomCodeInLink(Uri.parse('/r/K7M2QX')), 'K7M2QX');
    });

    test('is null for other paths and for symbols outside the alphabet', () {
      expect(findRoomCodeInLink(Uri.parse('/home')), isNull);
      expect(findRoomCodeInLink(Uri.parse('/r/K7M2Q')), isNull);
      expect(findRoomCodeInLink(Uri.parse('/r/K7M2Q0')), isNull);
      expect(findRoomCodeInLink(Uri.parse('/r/K7M2QX/extra')), isNull);
    });
  });

  test('a signed-in player who opens a link joins its room', () async {
    final harness = BattleSessionHarness()
      ..adapter = FakeHttpAdapter(
        (request) => request.path.endsWith('/battle-rooms/join')
            ? jsonResponse(roomJson())
            : jsonResponse(meJson),
      );
    final container = await harness.createContainer();

    container
        .read(roomLinkViewModelProvider.notifier)
        .rememberRoomCode('K7M2QX');
    await pumpEventQueue();

    expect(
      container.read(roomLinkViewModelProvider)?.status,
      RoomLinkStatus.joined,
    );
    expect(container.read(battleSessionProvider).room?.code, 'K7M2QX');
  });

  test('a refused join keeps the server code for the screen', () async {
    final harness = BattleSessionHarness()
      ..adapter = FakeHttpAdapter(
        (request) => request.path.endsWith('/battle-rooms/join')
            ? problemResponse(409, 'ROOM_FULL')
            : jsonResponse(meJson),
      );
    final container = await harness.createContainer();

    container
        .read(roomLinkViewModelProvider.notifier)
        .rememberRoomCode('K7M2QX');
    await pumpEventQueue();

    final link = container.read(roomLinkViewModelProvider);
    expect(link?.status, RoomLinkStatus.failed);
    expect(link?.errorCode, 'ROOM_FULL');
  });

  test('a signed-out player keeps the code until sign-in', () async {
    final container = ProviderContainer(overrides: await createTestOverrides());
    addTearDown(container.dispose);

    container
        .read(roomLinkViewModelProvider.notifier)
        .rememberRoomCode('K7M2QX');
    await pumpEventQueue();

    final link = container.read(roomLinkViewModelProvider);
    expect(link?.code, 'K7M2QX');
    expect(link?.status, RoomLinkStatus.waitingForSignIn);
  });
}
