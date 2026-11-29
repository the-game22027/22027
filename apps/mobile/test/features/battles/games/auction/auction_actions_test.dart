import 'package:flutter_test/flutter_test.dart';
import 'package:the_game/features/battles/games/auction/presentation/actions/auction_actions.dart';

import '../../support/battle_fixtures.dart';
import '../../support/battle_session_harness.dart';

void main() {
  late BattleSessionHarness harness;

  setUp(() => harness = BattleSessionHarness());

  test('auction commands name the current round', () async {
    final container = await harness.createContainer();
    final controller = harness.controllerOf(container);

    await harness.receiveBattleFound(container);
    harness.socket.receive(
      'round:start',
      battleEnvelope('round:start', 2, {
        'roundNo': 1,
        'gameType': 'AUCTION',
        'lists': [
          for (var i = 0; i < 3; i++)
            {'title': 'list $i', 'answerCount': 6 + i},
        ],
        'pickerParticipantId': 'p-human',
        'pickDeadlineAt': '2026-11-12T10:00:10.000Z',
      }),
    );
    await pumpEventQueue();
    await controller.auction.pickList(2);
    await controller.auction.bid(5);
    await controller.auction.callBid();
    await controller.auction.answer('صلاح');

    final lastFour = harness.socket.sentCommands.reversed
        .take(4)
        .toList()
        .reversed;
    expect(
      [for (final (event, _) in lastFour) event],
      ['auction:pick', 'auction:bid', 'auction:call', 'auction:answer'],
    );
    final payloads = [for (final (_, payload) in lastFour) payload];
    expect(payloads[0]['list'], 2);
    expect(payloads[1]['amount'], 5);
    expect(payloads[3]['answer'], {'text': 'صلاح'});
    expect(payloads.every((payload) => payload['roundNo'] == 1), isTrue);
  });
}
