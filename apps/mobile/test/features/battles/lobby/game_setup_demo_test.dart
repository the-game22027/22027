import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/features/battles/battles_routes.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_socket_status.dart';

import '../../../helpers/fake_http_adapter.dart';
import '../arena/arena_harness.dart';
import '../support/battle_session_harness.dart';

void main() {
  late BattleSessionHarness harness;

  Future<GoRouter> openSetup(WidgetTester tester, GameType gameType) async {
    harness.adapter = FakeHttpAdapter(
      (RequestOptions request) => jsonResponse({'items': <Object>[]}),
    );
    final router = await pumpArena(
      tester,
      harness,
      location: PlayPaths.gameSetup(gameType),
      height: 1400,
      isMotionOff: true,
    );
    await tester.pump();
    for (var frame = 0; frame < 10; frame++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    return router;
  }

  setUp(() => harness = BattleSessionHarness());

  testWidgets(
    'the dev demo joins that game\'s own queue, then waits for a bot',
    (tester) async {
      final router = await openSetup(tester, GameType.vault);
      final button = find.text('جرّب ضد بوت');
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pump();
      await tester.pump();
      expect(router.state.uri.path, PlayPaths.searching);
      expect(router.state.uri.queryParameters['game'], 'VAULT');

      harness.socket.changeStatus(BattleSocketStatus.connected);
      await tester.pump();
      await tester.pump();

      final (_, payload) = harness.socket.sentCommands.firstWhere(
        (command) => command.$1 == 'matchmaking:join',
      );
      expect(payload['gameType'], 'VAULT');
    },
  );

  testWidgets('a game that needs three players has no one-bot demo yet', (
    tester,
  ) async {
    await openSetup(tester, GameType.imposter);
    expect(find.text('جرّب ضد بوت'), findsNothing);
  });
}
