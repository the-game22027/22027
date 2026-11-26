import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/features/battles/engine/data/parsers/battle_event_parser.dart';
import 'package:the_game/features/battles/games/high_press/domain/events/high_press_events.dart';
import 'package:the_game/features/battles/games/high_press/domain/models/press_card.dart';

import '../../support/battle_fixtures.dart';
import 'high_press_payloads.dart';

void main() {
  test('HIGH_PRESS is a known game type', () {
    expect(findGameTypeByCode('HIGH_PRESS'), GameType.highPress);
    expect(convertGameTypeToCode(GameType.highPress), 'HIGH_PRESS');
  });

  test(
    'round:start reads the base card, the pot ladder and the burned names',
    () {
      final started =
          parseBattleServerEvent(
                'round:start',
                battleEnvelope(
                  'round:start',
                  2,
                  highPressRoundStart(
                    burned: [
                      {'entityId': 'e-bale', 'name': 'Gareth Bale'},
                    ],
                  ),
                ),
              )
              as HighPressRoundStarted;

      expect(started.base.group, PressCardGroup.club);
      expect(started.pots, [6, 10, 16, 24, 34]);
      expect(started.claimsLeft['p-bot'], 1);
      expect(started.burned.single.name, 'Gareth Bale');
      expect(started.firstMoverParticipantId, 'p-human');
    },
  );

  test(
    'press:turn has the dealt cards only in your copy; a new group is unknown',
    () {
      HighPressTurnStarted parseTurn(List<Object?>? cards) =>
          parseBattleServerEvent(
                'press:turn',
                battleEnvelope('press:turn', 3, highPressTurn(cards: cards)),
              )
              as HighPressTurnStarted;

      final mine = parseTurn([
        goalkeeperCard,
        {'cardId': 'honour:new-kind', 'group': 'TROPHY', 'label': '?'},
      ]);
      expect(mine.cards.map((card) => card.cardId), [
        'pos:GK',
        'honour:new-kind',
      ]);
      expect(mine.cards.last.group, PressCardGroup.unknown);
      expect(mine.turnDeadlineAt, DateTime.utc(2026, 11, 12, 10, 0, 12));
      expect(parseTurn(null).cards, isEmpty);
    },
  );

  test('press:stacked and press:prove-started read the card and the proof', () {
    final stacked =
        parseBattleServerEvent(
              'press:stacked',
              battleEnvelope('press:stacked', 4, goalkeeperStacked()),
            )
            as HighPressCardStacked;
    expect(stacked.card.group, PressCardGroup.position);
    expect(stacked.pot, 10);

    final proof =
        parseBattleServerEvent(
              'press:prove-started',
              battleEnvelope('press:prove-started', 5, {
                'roundNo': 1,
                'kind': 'CHALLENGE',
                'callerId': 'p-bot',
                'proverId': 'p-human',
                'pot': 10,
                'proveDeadlineAt': '2026-11-12T10:00:30.000Z',
              }),
            )
            as HighPressProofStarted;
    expect(proof.kind, PressProofKind.challenge);
    expect(proof.proverId, 'p-human');
  });
}
