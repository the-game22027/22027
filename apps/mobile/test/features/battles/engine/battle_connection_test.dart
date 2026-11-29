import 'package:flutter_test/flutter_test.dart';

import '../support/battle_session_harness.dart';
import '../support/battle_types.dart';

void main() {
  late BattleSessionHarness harness;

  setUp(() => harness = BattleSessionHarness());

  test(
    'connecting synchronizes the clock and resyncs a running battle',
    () async {
      final container = await harness.createContainer();
      harness.socket.answerCommand = (event, payload) => event == 'time:sync'
          ? BattleCommandAccepted({
              't0': payload['t0'],
              'serverTime': harness.deviceNow
                  .add(const Duration(seconds: 2))
                  .toIso8601String(),
            })
          : const BattleCommandRejected('NOT_PARTICIPANT');
      await harness.receiveBattleFound(container);

      harness.socket.changeStatus(BattleSocketStatus.connected);
      await pumpEventQueue();

      final session = container.read(battleSessionProvider);
      expect(session.connection, BattleSocketStatus.connected);
      expect(harness.socket.sentEventNames, [
        ...List.filled(5, 'time:sync'),
        'battle:resync',
      ]);
      expect(session.clock.offset, const Duration(seconds: 2));
    },
  );

  test('a refused handshake refreshes the token once, then reconnects', () async {
    final container = await harness.createContainer();
    harness.controllerOf(container).connect();

    harness.socket.changeStatus(BattleSocketStatus.refused);
    await pumpEventQueue();
    harness.socket.changeStatus(BattleSocketStatus.connecting);
    harness.socket.changeStatus(BattleSocketStatus.refused);
    await pumpEventQueue();

    // One REST call lets the auth interceptor refresh; no second loop after another refusal.
    expect(harness.adapter.sentRequests.map((request) => request.path), [
      '/v1/me',
    ]);
    expect(
      harness.adapter.sentRequests.single.headers['Authorization'],
      'Bearer test-access-token',
    );
    expect(harness.socket.connectCount, 2);
  });
}
