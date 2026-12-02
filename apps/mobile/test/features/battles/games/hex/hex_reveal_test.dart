import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/battles/engine/domain/events/battle_flow_events.dart';
import 'package:the_game/features/battles/games/hex/domain/models/hex_reveal.dart';

RoundEnded buildHexEnded(Map<String, Object?> reveal, List<String> winners) =>
    RoundEnded(
      serverTime: DateTime.utc(2026, 11, 12, 10, 4),
      battleId: 'b-1',
      seq: 40,
      roundNo: 1,
      questionId: 'q-board',
      winnerParticipantIds: winners,
      reveal: reveal,
      pointsByParticipant: const {},
      scores: const [],
    );

void main() {
  test('reads a connected board: the path and every owner', () {
    final reveal = tryReadHexReveal(
      buildHexEnded(
        {
          'outcome': 'CONNECTED',
          'path': [3, 4, 5],
          'owners': ['p-bot', null, null, 'p-human', 'p-human', 'p-human'],
        },
        ['p-human'],
      ),
    )!;
    expect(reveal.end, HexBoardEnd.connected);
    expect(reveal.path, [3, 4, 5]);
    expect(reveal.countCellsOf('p-human'), 3);
    expect(reveal.countCellsOf('p-bot'), 1);
    expect(reveal.questionId, 'q-board');
  });

  test('a board that ran out of picks has no path', () {
    final reveal = tryReadHexReveal(
      buildHexEnded({
        'outcome': 'MAX_PICKS',
        'owners': [null, 'p-bot'],
      }, const []),
    )!;
    expect(reveal.end, HexBoardEnd.maxPicks);
    expect(reveal.path, isEmpty);
  });

  test("another game's reveal is not a board", () {
    expect(
      tryReadHexReveal(buildHexEnded({'chain': <Object>[]}, const [])),
      isNull,
    );
  });
}
