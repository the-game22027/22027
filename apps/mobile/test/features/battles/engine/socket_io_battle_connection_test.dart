import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/battles/engine/data/services/socket_io_battle_connection.dart';
import 'package:the_game/features/battles/engine/domain/events/battle_lifecycle_events.dart';
import 'package:the_game/features/battles/engine/domain/events/battle_server_event.dart';

const _errorPayload = {
  'type': 'error',
  'serverTime': '2026-12-11T10:00:00.000Z',
  'data': {'code': 'NO_CONTENT', 'message': 'No battle could be started'},
};

SocketIoBattleConnection _buildConnection() => SocketIoBattleConnection(
  apiBaseUrl: 'http://localhost:1',
  readAccessToken: () => null,
);

void main() {
  test('a server event is passed on while the connection is open', () async {
    final connection = _buildConnection();
    final events = <BattleServerEvent>[];
    connection.events.listen(events.add);

    connection.handleServerEvent('error', _errorPayload);
    await pumpEventQueue();
    connection.dispose();

    expect(events.single, isA<BattleServerError>());
  });

  test('a server event after dispose is ignored, not thrown', () {
    final connection = _buildConnection()..dispose();

    expect(
      () => connection.handleServerEvent('error', _errorPayload),
      returnsNormally,
    );
  });
}
