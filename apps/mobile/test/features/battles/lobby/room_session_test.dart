import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/core/models/game_type.dart';

import '../../../helpers/fake_http_adapter.dart';
import '../support/battle_session_harness.dart';
import '../support/battle_types.dart';
import 'lobby_fixtures.dart';

void main() {
  late BattleSessionHarness harness;

  setUp(() => harness = BattleSessionHarness());

  test(
    'a room created over REST, then kept up to date by room events; old ones are dropped',
    () async {
      harness.adapter = FakeHttpAdapter(
        (request) => request.path.contains('/battle-rooms')
            ? jsonResponse(roomJson(), status: 201)
            : jsonResponse(meJson),
      );
      final container = await harness.createContainer();
      final controller = harness.controllerOf(container);

      final created = await controller.createRoom(GameType.vault);
      expect(created.code, 'K7M2QX');
      expect(container.read(battleSessionProvider).room?.id, 'r-1');

      harness.socket.receive(
        'room:updated',
        roomEnvelope('room:updated', 3, {
          'room': roomJson(memberIds: ['u-1', 'u-2', 'u-3']),
        }),
      );
      await pumpEventQueue();
      expect(container.read(battleSessionProvider).room?.members, hasLength(3));

      harness.socket.receive(
        'room:updated',
        roomEnvelope('room:updated', 2, {
          'room': roomJson(memberIds: ['u-1', 'u-2']),
        }),
      );
      await pumpEventQueue();
      expect(container.read(battleSessionProvider).room?.members, hasLength(3));

      harness.socket.receive(
        'room:closed',
        roomEnvelope('room:closed', 4, {'roomId': 'r-1', 'reason': 'IDLE'}),
      );
      await pumpEventQueue();
      final session = container.read(battleSessionProvider);
      expect(session.room, isNull);
      expect(session.roomEndReason, 'IDLE');
    },
  );

  test(
    'a room reads its list of games, and the host sends a new one',
    () async {
      harness.adapter = FakeHttpAdapter((request) => jsonResponse(roomJson()));
      final container = await harness.createContainer();
      final controller = harness.controllerOf(container);
      await controller.createRoom(GameType.vault);

      final room = await controller.updateRoom(
        segments: const [
          RoomSegmentChoice(gameType: GameType.vault),
          RoomSegmentChoice(gameType: GameType.buzzer, roundCount: 5),
        ],
      );

      expect(
        room.segments.map((segment) => (segment.gameType, segment.roundCount)),
        [(GameType.vault, 3), (GameType.buzzer, 5)],
      );
      expect(jsonDecode(harness.adapter.sentRequests.last.data as String), {
        'segments': [
          {'gameType': 'VAULT'},
          {'gameType': 'BUZZER', 'roundCount': 5},
        ],
      });
    },
  );

  test(
    'room:resync brings back the room as it is now, and a removal clears it',
    () async {
      harness.adapter = FakeHttpAdapter(
        (request) => request.path.contains('/battle-rooms')
            ? jsonResponse(roomJson())
            : jsonResponse(meJson),
      );
      final container = await harness.createContainer();
      final controller = harness.controllerOf(container);
      await controller.joinRoom('k7m2qx');

      harness.socket.answerCommand = (_, payload) => BattleCommandAccepted({
        ...payload,
        'accepted': true,
        'data': {
          'room': roomJson(memberIds: ['u-1', 'u-2'], status: 'IN_BATTLE'),
        },
      });
      await controller.resynchronizeRoom();
      final (event, payload) = harness.socket.sentCommands.last;
      expect(event, 'room:resync');
      expect(payload['roomId'], 'r-1');
      expect(
        container.read(battleSessionProvider).room?.status,
        RoomStatus.inBattle,
      );

      harness.socket.receive(
        'room:removed',
        roomEnvelope('room:removed', 5, {'roomId': 'r-1'}),
      );
      await pumpEventQueue();
      expect(container.read(battleSessionProvider).room, isNull);
      expect(container.read(battleSessionProvider).roomEndReason, 'REMOVED');
    },
  );
}
