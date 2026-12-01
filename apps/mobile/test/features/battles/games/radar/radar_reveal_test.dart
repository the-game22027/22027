import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/battles/engine/domain/events/battle_flow_events.dart';
import 'package:the_game/features/battles/games/radar/domain/models/radar_reveal.dart';
import 'package:the_game/features/battles/games/radar/domain/models/radar_reveal_reader.dart';

import '../../support/battle_state_helpers.dart';
import 'radar_payloads.dart';

void main() {
  RoundEnded ended(Map<String, Object?> data) =>
      event('round:result', 9, data) as RoundEnded;

  test(
    'a found round reads the finder, both hidden players and both readings',
    () {
      final reveal = tryReadRadarReveal(ended(radarRoundResult()))!;

      expect(reveal.outcome, RadarOutcome.found);
      expect(reveal.finderId, 'p-human');
      expect(reveal.hiddenBy('p-bot')?.name, 'ماني');
      expect(reveal.hiddenBy('p-human')?.name, 'نوير');
      expect(reveal.guessesOf('p-human'), hasLength(2));
      expect(reveal.guessesOf('p-human').last.guessNo, 2);
      expect(reveal.guessesOf('p-human').first.entity?.name, 'دروجبا');
      expect(reveal.bestHits, {'p-human': 5, 'p-bot': 4});
      expect(reveal.pointsByParticipant, {'p-human': 1});
    },
  );

  test('a round nobody found has no finder and can still have a winner', () {
    final reveal = tryReadRadarReveal(
      ended(
        radarRoundResult(
          outcome: 'NOBODY_FOUND',
          finderId: null,
          winners: const [],
        ),
      ),
    )!;

    expect(reveal.outcome, RadarOutcome.nobodyFound);
    expect(reveal.finderId, isNull);
    expect(reveal.winnerIds, isEmpty);
  });

  test('another game\'s reveal is not a radar reveal', () {
    final other = ended({
      ...radarRoundResult(),
      'reveal': {'outcome': 'PROVEN', 'stack': <Object>[]},
    });

    expect(tryReadRadarReveal(other), isNull);
  });
}
