/// `MINES` battles in the states of the artboards (`MinesPlay`, `MinesResult`), built from the
/// server events in `mines_events.dart`.
library;

import 'package:the_game/core/models/entity_ref.dart';
import 'package:the_game/features/battles/engine/domain/events/battle_lifecycle_events.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/domain/reducers/battle_reducer.dart';
import 'package:the_game/features/battles/games/mines/domain/models/mines_round.dart';

import '../../../support/battle_state_helpers.dart';
import 'mines_events.dart';

/// Two safe answers, then your turn (`MinesMyTurn`).
List<RawEvent> myTurnEvents() => [
  ...minesStartEvents(),
  minesTurnEvent(4, 'p-human', 1, first: true),
  minesAnsweredEvent(
    5,
    'p-human',
    'SAFE',
    player: minesPlayerJson('benzema', 'كريم بنزيما'),
    hearts: (3, 3),
    answersLeft: 23,
  ),
  minesTurnEvent(6, 'p-bot', 2),
  minesAnsweredEvent(
    7,
    'p-bot',
    'SAFE',
    player: minesPlayerJson('mbappe', 'كيليان مبابي'),
    hearts: (3, 3),
    answersLeft: 22,
  ),
  minesTurnEvent(8, 'p-human', 3),
];

/// You named Zidane, the rival's mine (`MinesBoom`).
List<RawEvent> boomEvents() => [
  ...myTurnEvents(),
  minesAnsweredEvent(
    9,
    'p-human',
    'MINE',
    player: minesPlayerJson('zidane', 'زين الدين زيدان'),
    buriedBy: 'p-bot',
    hearts: (2, 3),
    answersLeft: 21,
    botMinesLeft: 2,
  ),
  minesTurnEvent(10, 'p-bot', 4),
];

/// The rival named a wrong player, then your clock ran out (`MinesBotTurn`).
List<RawEvent> rivalTurnEvents() => [
  ...myTurnEvents(),
  minesAnsweredEvent(9, 'p-human', 'TIMEOUT', hearts: (2, 3), answersLeft: 22),
  minesTurnEvent(10, 'p-bot', 4),
];

/// Your detector says the name is the rival's mine (`MinesDetector`).
List<RawEvent> detectorMineEvents() => [
  ...myTurnEvents(),
  (
    'mines:scanned',
    9,
    {
      'roundNo': 1,
      'participantId': 'p-human',
      'turnDeadlineAt': '2026-11-12T10:00:05.000Z',
      'result': 'MINE',
    },
  ),
];

/// The round is over: the rival lost the last heart (`MinesResult`).
List<RawEvent> resultEvents() => [
  ...boomEvents(),
  (
    'round:result',
    11,
    {
      'roundNo': 1,
      'questionId': 'q-mines-1',
      'winnerParticipantIds': ['p-human'],
      'reveal': {
        'reason': 'LAST_HEART',
        'mines': [
          {
            'participantId': 'p-human',
            'mines': [
              {'player': myMinesJson[0], 'exploded': false, 'auto': false},
              {'player': myMinesJson[1], 'exploded': false, 'auto': true},
              {'player': myMinesJson[2], 'exploded': false, 'auto': false},
            ],
          },
          {
            'participantId': 'p-bot',
            'mines': [
              {
                'player': minesPlayerJson('zidane', 'زين الدين زيدان'),
                'exploded': true,
                'auto': false,
              },
              {
                'player': minesPlayerJson('anelka', 'نيكولا أنيلكا'),
                'exploded': false,
                'auto': false,
              },
            ],
          },
        ],
        'sampleAnswers': [
          minesPlayerJson('griezmann', 'أنطوان جريزمان'),
          minesPlayerJson('hernandez', 'تيو هرنانديز'),
        ],
      },
      'points': [
        {'participantId': 'p-human', 'points': 3},
      ],
      'scores': [
        {'participantId': 'p-human', 'score': 3},
        {'participantId': 'p-bot', 'score': 1},
      ],
    },
  ),
];

BattleState minesStateOf(List<RawEvent> events, {bool withDetector = true}) =>
    applyAll(
      createBattleStateFromFound(
        event('battle:found', 1, minesFoundData(withDetector: withDetector))
            as BattleFound,
      ),
      [for (final (type, seq, data) in events) event(type, seq, data)],
    );

/// Burying with two mines down, as the bury acks left it (`MinesPlay`, `bury`).
BattleState buryingState() {
  final state = minesStateOf(minesStartEvents());
  final round = state.currentRound! as MinesRound;
  return state.copyWith(
    currentRound: () => round.copyWith(
      yourMines: [
        for (final mine in myMinesJson.take(2))
          MineRef(
            player: EntityRef(
              entityId: mine['entityId']! as String,
              name: mine['name']! as String,
            ),
            wasBuriedByServer: false,
          ),
      ],
      wrongTriesLeft: 3,
    ),
  );
}
