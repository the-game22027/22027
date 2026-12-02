import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/battles/engine/domain/events/battle_flow_events.dart';
import 'package:the_game/features/battles/games/auction/domain/models/auction_reveal.dart';

RoundEnded buildAuctionEnded(
  Map<String, Object?> reveal,
  List<String> winners,
) => RoundEnded(
  serverTime: DateTime.utc(2026, 11, 12, 10, 2),
  battleId: 'b-1',
  seq: 30,
  roundNo: 2,
  questionId: 'q-lot',
  winnerParticipantIds: winners,
  reveal: reveal,
  pointsByParticipant: const {},
  scores: const [],
);

void main() {
  const salah = {'entityId': 'salah', 'name': 'محمد صلاح'};
  const mane = {'entityId': 'mane', 'name': 'ساديو ماني'};
  const matip = {'entityId': 'matip', 'name': 'جويل ماتيب'};

  test('reads a stolen round: the whole list with who said each name', () {
    final reveal = tryReadAuctionReveal(
      buildAuctionEnded(
        {
          'list': 1,
          'outcome': 'STOLEN',
          'bid': 6,
          'answers': [
            {'player': salah, 'saidBy': 'p-bot'},
            {'player': mane, 'saidBy': 'p-human'},
            {'player': matip},
          ],
        },
        ['p-human'],
      ),
    )!;
    expect(reveal.end, AuctionRoundEnd.stolen);
    expect(reveal.listIndex, 1);
    expect(reveal.bid, 6);
    expect(reveal.names, hasLength(3));
    expect(reveal.countSaidBy('p-bot'), 1);
    expect(reveal.names.last.saidBy, isNull);
    expect(reveal.questionId, 'q-lot');
  });

  test('a bust has no winner', () {
    final reveal = tryReadAuctionReveal(
      buildAuctionEnded({
        'list': 0,
        'outcome': 'BUST',
        'answers': <Object>[],
      }, const []),
    )!;
    expect(reveal.end, AuctionRoundEnd.bust);
    expect(reveal.bid, isNull);
    expect(reveal.winnerIds, isEmpty);
  });

  test("another game's reveal is not an auction round", () {
    expect(
      tryReadAuctionReveal(buildAuctionEnded({'rooms': <Object>[]}, const [])),
      isNull,
    );
  });
}
