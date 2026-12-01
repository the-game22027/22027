import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/core/session/session_controller.dart';
import 'package:the_game/features/battles/engine/presentation/view_models/foreground_battle_socket.dart';

import '../../../helpers/fake_http_adapter.dart';
import '../support/battle_session_harness.dart';
import '../support/battle_types.dart';
import 'lobby_fixtures.dart';

void main() {
  late BattleSessionHarness harness;

  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    harness = BattleSessionHarness();
  });

  test(
    'a signed-in player has the socket open, signing out closes it',
    () async {
      final container = await harness.createContainer();
      container.listen(foregroundBattleSocketProvider, (_, _) {});

      expect(harness.socket.connectCount, 1);

      await container.read(sessionControllerProvider.notifier).endSession();
      await pumpEventQueue();
      expect(harness.socket.disconnectCount, 1);
    },
  );

  test(
    'a lobby reads its room again after a reconnect, with the friend who joined meanwhile',
    () async {
      harness.adapter = FakeHttpAdapter(
        (request) => request.path.contains('/battle-rooms')
            ? jsonResponse(roomJson(), status: 201)
            : jsonResponse(meJson),
      );
      final container = await harness.createContainer();
      await harness.controllerOf(container).joinRoom('k7m2qx');
      harness.socket.answerCommand = (event, payload) => BattleCommandAccepted({
        ...payload,
        'accepted': true,
        if (event == 'room:resync')
          'data': {
            'room': roomJson(memberIds: ['u-1', 'u-2', 'u-3']),
          },
      });

      harness.socket.changeStatus(BattleSocketStatus.connected);
      await pumpEventQueue();

      expect(harness.socket.sentEventNames, contains('room:resync'));
      expect(container.read(battleSessionProvider).room?.members, hasLength(3));
    },
  );
}
