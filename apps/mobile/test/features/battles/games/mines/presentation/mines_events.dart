/// The server events of the `MINES` test battles, as the socket delivers them. The device clock
/// of the tests is 10:00:00, so a deadline at 10:00:08 shows 00:08.
library;

import '../../../support/battle_fixtures.dart';

typedef RawEvent = (String type, int seq, Map<String, Object?> data);

Map<String, Object?> minesPlayerJson(String id, String name) => {
  'entityId': id,
  'name': name,
};

/// Your three mines in every test battle.
final myMinesJson = [
  minesPlayerJson('varane', 'رافاييل فاران'),
  minesPlayerJson('makelele', 'كلود ماكيليلي'),
  minesPlayerJson('camavinga', 'إدواردو كامافينجا'),
];

/// The `battle:found` of these battles; the config is the segment's public rules.
Map<String, Object?> minesFoundData({bool withDetector = true}) => {
  'gameType': 'MINES',
  'mode': 'MATCHMAKING',
  'players': [humanPlayerJson, botPlayerJson],
  'youParticipantId': 'p-human',
  'config': {
    'roundCount': 1,
    'betweenRoundsMs': 3000,
    'burying': {'minesPerPlayer': 3, 'ms': 20000, 'maxWrongTries': 3},
    'turnMs': 10000,
    'hearts': 3,
    if (withDetector) 'detector': {'usesPerBattle': 1, 'costMs': 3000},
  },
  'readyDeadlineAt': '2026-11-12T10:00:10.000Z',
};

List<RawEvent> minesStartEvents() => [
  (
    'battle:started',
    2,
    {
      'startedAt': '2026-11-12T10:00:00.000Z',
      'players': [humanPlayerJson, botPlayerJson],
    },
  ),
  (
    'round:start',
    3,
    {
      'roundNo': 1,
      'gameType': 'MINES',
      'criteria': [
        {
          'kind': 'CLUB',
          'entity': minesPlayerJson('real-madrid', 'ريال مدريد'),
        },
        {'kind': 'NATIONALITY', 'entity': minesPlayerJson('france', 'فرنسا')},
      ],
      'answerCount': 24,
      'minesPerPlayer': 3,
      'hearts': 3,
      'buryDeadlineAt': '2026-11-12T10:00:16.000Z',
      'firstTurnParticipantId': 'p-human',
    },
  ),
];

/// `mines:turn`; [first] carries your mines, as the first turn of a round does.
RawEvent minesTurnEvent(
  int seq,
  String who,
  int turnNo, {
  bool first = false,
}) => (
  'mines:turn',
  seq,
  {
    'roundNo': 1,
    'participantId': who,
    'turnNo': turnNo,
    'turnDeadlineAt': '2026-11-12T10:00:08.000Z',
    if (first)
      'yourMines': [
        for (final mine in myMinesJson)
          {'player': mine, 'auto': false, 'exploded': false},
      ],
  },
);

/// `mines:answered` with the hearts and counts after it; [hearts] is (you, the rival).
RawEvent minesAnsweredEvent(
  int seq,
  String who,
  String outcome, {
  required (int, int) hearts,
  required int answersLeft,
  Map<String, Object?>? player,
  String? buriedBy,
  int botMinesLeft = 3,
}) => (
  'mines:answered',
  seq,
  {
    'roundNo': 1,
    'participantId': who,
    'outcome': outcome,
    'player': ?player,
    'buriedBy': ?buriedBy,
    'hearts': [
      {'participantId': 'p-human', 'hearts': hearts.$1},
      {'participantId': 'p-bot', 'hearts': hearts.$2},
    ],
    'answersLeft': answersLeft,
    'minesLeft': [
      {'participantId': 'p-human', 'minesLeft': 3},
      {'participantId': 'p-bot', 'minesLeft': botMinesLeft},
    ],
  },
);
