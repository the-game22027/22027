import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/battles/battles_providers.dart';
import 'package:the_game/features/battles/engine/presentation/view_models/battle_session_view_model.dart';

import '../../../helpers/fake_http_adapter.dart';
import '../../../helpers/test_overrides.dart';
import 'battle_fixtures.dart';
import 'fake_battle_socket_connection.dart';

/// A signed-in battle session over a fake socket, for tests that send commands.
class BattleSessionHarness {
  final socket = FakeBattleSocketConnection();

  /// Replace it before [createContainer] to answer REST calls differently.
  FakeHttpAdapter adapter = FakeHttpAdapter((_) => jsonResponse(meJson));

  /// The room links the player sent to the share sheet.
  List<String> sharedLinks = [];
  final deviceNow = DateTime.utc(2026, 11, 12, 10);

  Future<ProviderContainer> createContainer() async {
    final container = await createSignedInTestContainer(
      adapter,
      extraOverrides: [
        battleSocketConnectionProvider.overrideWithValue(socket),
        deviceClockProvider.overrideWithValue(() => deviceNow),
        roomLinkSharerProvider.overrideWithValue(
          (link) async => sharedLinks.add(link),
        ),
      ],
    );
    container.listen(battleSessionProvider, (_, _) {});
    return container;
  }

  BattleSessionViewModel controllerOf(ProviderContainer container) =>
      container.read(battleSessionProvider.notifier);

  /// `battle:found` of a BUZZER matchmaking battle between `p-human` (you) and `p-bot`.
  Future<void> receiveBattleFound(ProviderContainer container) async {
    socket.receive(
      'battle:found',
      battleEnvelope('battle:found', 1, {
        'gameType': 'BUZZER',
        'mode': 'MATCHMAKING',
        'players': [humanPlayerJson, botPlayerJson],
        'youParticipantId': 'p-human',
        'config': {'roundCount': 2},
        'readyDeadlineAt': '2026-11-12T10:00:10.000Z',
      }),
    );
    await pumpEventQueue();
  }
}
