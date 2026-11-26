import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/battles/engine/data/parsers/battle_event_parser.dart';
import 'package:the_game/features/battles/games/grid/domain/events/grid_events.dart';
import 'package:the_game/features/battles/games/grid/domain/models/grid_round.dart';
import 'package:the_game/features/battles/games/reveal/domain/events/reveal_events.dart';

import '../../support/battle_fixtures.dart';

void main() {
  test('round:start is a reveal round or a grid round by its fields', () {
    final reveal =
        parseBattleServerEvent(
              'round:start',
              battleEnvelope('round:start', 3, {
                'roundNo': 1,
                'gameType': 'CAREER',
                'answerKind': 'PLAYER',
                'stepCount': 6,
              }),
            )
            as RevealRoundStarted;
    final grid =
        parseBattleServerEvent(
              'round:start',
              battleEnvelope('round:start', 3, {
                'roundNo': 1,
                'gameType': 'GRID',
                'rows': [
                  for (final name in ['A', 'B', 'C'])
                    {
                      'kind': 'CLUB',
                      'entity': {'entityId': 'c-$name', 'name': name},
                    },
                ],
                'cols': [
                  for (final name in ['X', 'Y', 'Z'])
                    {
                      'kind': 'NATIONALITY',
                      'entity': {'entityId': 'n-$name', 'name': name},
                    },
                ],
                'firstTurnParticipantId': 'p-bot',
              }),
            )
            as GridRoundStarted;

    expect(reveal.answerKind.code, 'PLAYER');
    expect(reveal.stepCount, 6);
    expect(grid.cols.first.kind, GridCriterionKind.nationality);
    expect(grid.firstTurnParticipantId, 'p-bot');
  });
}
