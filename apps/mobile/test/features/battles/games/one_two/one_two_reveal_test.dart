import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/battles/engine/domain/events/battle_flow_events.dart';
import 'package:the_game/features/battles/games/one_two/domain/models/one_two_reveal.dart';

RoundEnded buildEnded(
  Map<String, Object?> reveal, {
  List<String> winners = const [],
}) => RoundEnded(
  serverTime: DateTime.utc(2026, 11, 12, 10, 1),
  battleId: 'b-1',
  seq: 9,
  roundNo: 2,
  questionId: 'q-seed',
  winnerParticipantIds: winners,
  reveal: reveal,
  pointsByParticipant: const {},
  scores: const [],
);

void main() {
  const bale = {'entityId': 'bale', 'name': 'بيل'};
  const godin = {'entityId': 'godin', 'name': 'جودين'};

  test('reads a missed rally: the chain, the miss and the examples', () {
    final reveal = tryReadOneTwoReveal(
      buildEnded(
        {
          'seed': bale,
          'chain': [
            {
              'entity': godin,
              'passType': 'FACED_IN_FINAL',
              'returnedBy': 'p-bot',
              'evidence': 'نهائي 2016',
            },
          ],
          'endReason': 'MISSED',
          'missed': {
            'participantId': 'p-human',
            'reason': 'BURNED',
            'passType': 'FACED_IN_FINAL',
          },
          'examples': [
            {'entityId': 'ronaldo', 'name': 'رونالدو'},
          ],
        },
        winners: ['p-bot'],
      ),
    )!;
    expect(reveal.roundNo, 2);
    expect(reveal.questionId, 'q-seed');
    expect(reveal.endReason, OneTwoEndReason.missed);
    expect(reveal.miss?.reason, 'BURNED');
    expect(reveal.miss?.participantId, 'p-human');
    expect(reveal.lastBall.name, 'جودين');
    expect(reveal.examples.single.name, 'رونالدو');
    expect(reveal.winnerIds, ['p-bot']);
  });

  test('reads a dead end with no miss and no winner', () {
    final reveal = tryReadOneTwoReveal(
      buildEnded({
        'seed': bale,
        'chain': <Object>[],
        'endReason': 'DEAD_END',
        'missed': null,
        'examples': <Object>[],
      }),
    )!;
    expect(reveal.endReason, OneTwoEndReason.deadEnd);
    expect(reveal.miss, isNull);
    expect(reveal.lastBall.name, 'بيل');
    expect(reveal.winnerIds, isEmpty);
  });

  test("another game's reveal is not a rally", () {
    expect(
      tryReadOneTwoReveal(buildEnded({'rooms': <Object>[], 'reached': {}})),
      isNull,
    );
  });
}
