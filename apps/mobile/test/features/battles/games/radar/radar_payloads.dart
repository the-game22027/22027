/// `RADAR` payloads as the server sends them (`08` §22, `WEBSOCKET.md` §8d).
library;

Map<String, Object?> radarFacts({
  String nation = 'السنغال',
  String line = 'مهاجم',
  int born = 1992,
  int ucl = 1,
  String worldCup = 'شارك',
  int ballonDor = 0,
}) => {
  'facts': [
    {
      'axis': 'NATION',
      'value': {'label': nation},
    },
    {
      'axis': 'POSITION',
      'value': {'label': line},
    },
    {
      'axis': 'BORN',
      'value': {'number': born},
    },
    {
      'axis': 'UCL',
      'value': {'number': ucl},
    },
    {
      'axis': 'WORLD_CUP',
      'value': {'label': worldCup},
    },
    {
      'axis': 'BALLON_DOR',
      'value': {'number': ballonDor},
    },
  ],
};

Map<String, Object?> radarCard(String id, String name) => {
  'entity': {'entityId': id, 'name': name},
  ...radarFacts(),
};

const radarAxisCodes = [
  'NATION',
  'POSITION',
  'BORN',
  'UCL',
  'WORLD_CUP',
  'BALLON_DOR',
];

/// Your own deal of three: the second card is the one a test hides.
Map<String, Object?> radarRoundStart() => {
  'roundNo': 1,
  'gameType': 'RADAR',
  'cards': [
    radarCard('e-cafu', 'كافو'),
    radarCard('e-neuer', 'نوير'),
    radarCard('e-messi', 'ميسي'),
  ],
  'axes': radarAxisCodes,
  'maxGuesses': 8,
  'scoutsLeft': 1,
  'hideDeadlineAt': '2026-11-12T10:00:10.000Z',
};

Map<String, Object?> radarHidden(String participantId, {bool auto = false}) => {
  'roundNo': 1,
  'participantId': participantId,
  'auto': auto,
};

Map<String, Object?> radarHunt({bool withHidden = true}) => {
  'roundNo': 1,
  'huntDeadlineAt': '2026-11-12T10:01:25.000Z',
  'maxGuesses': 8,
  if (withHidden) 'hidden': radarCard('e-neuer', 'نوير'),
};

List<Map<String, Object?>> _tiles(List<String> states, {required bool full}) =>
    [
      for (final (index, state) in states.indexed)
        {
          'axis': radarAxisCodes[index],
          'state': state,
          if (full && index == 2) 'arrow': 'UP',
          if (full)
            'value': index == 2 || index == 3 || index == 5
                ? {'number': index * 3}
                : {'label': 'قيمة'},
        },
    ];

/// Your own reading: the guessed player, every tile with its value and arrow.
Map<String, Object?> radarReadOwn({int guessNo = 1}) => {
  'roundNo': 1,
  'participantId': 'p-human',
  'guessNo': guessNo,
  'entity': {'entityId': 'e-drogba', 'name': 'دروجبا'},
  'tiles': _tiles(['NEAR', 'HIT', 'MISS', 'HIT', 'HIT', 'HIT'], full: true),
};

/// The rival's reading in your copy: colours only, no name, no values.
Map<String, Object?> radarReadRival({int guessNo = 1}) => {
  'roundNo': 1,
  'participantId': 'p-bot',
  'guessNo': guessNo,
  'tiles': _tiles(['MISS', 'MISS', 'NEAR', 'HIT', 'MISS', 'HIT'], full: false),
};

/// `currentRound` of a `battle:snapshot` in [phase] (`WEBSOCKET.md` §4.3). While `HIDING` there
/// are no readings; in the hunt yours are in full and the rival's are colours only.
Map<String, Object?> radarSnapshotRound({
  String phase = 'HUNTING',
  bool hasHidden = true,
  bool hasScout = false,
}) {
  final isHiding = phase == 'HIDING';
  return {
    'roundNo': 1,
    'phase': phase,
    'hideDeadlineAt': '2026-11-12T10:00:10.000Z',
    'huntDeadlineAt': isHiding ? null : '2026-11-12T10:01:25.000Z',
    'cards': [
      radarCard('e-cafu', 'كافو'),
      radarCard('e-neuer', 'نوير'),
      radarCard('e-messi', 'ميسي'),
    ],
    'hidden': hasHidden ? radarCard('e-neuer', 'نوير') : null,
    'hiddenBy': [if (hasHidden) 'p-human', if (!isHiding) 'p-bot'],
    'readings': isHiding
        ? <Object?>[]
        : [
            {
              'participantId': 'p-human',
              'guesses': [radarReadOwn()],
            },
            {
              'participantId': 'p-bot',
              'guesses': [radarReadRival(), radarReadRival(guessNo: 2)],
            },
          ],
    'guessesLeft': 7,
    'maxGuesses': 8,
    'scoutsLeft': hasScout ? 0 : 1,
    'scout': hasScout
        ? {
            'axis': 'NATION',
            'value': {'label': 'السنغال'},
          }
        : null,
    'points': <String, Object?>{},
  };
}

/// `round:result` of a round [finderId] won by finding the hidden player.
Map<String, Object?> radarRoundResult({
  String outcome = 'FOUND',
  String? finderId = 'p-human',
  List<String> winners = const ['p-human'],
}) => {
  'roundNo': 1,
  'questionId': 'q-1',
  'winnerParticipantIds': winners,
  'reveal': {
    'outcome': outcome,
    'finderId': ?finderId,
    'hidden': [
      {
        'hiderId': 'p-bot',
        'entity': {'entityId': 'e-mane', 'name': 'ماني'},
      },
      {
        'hiderId': 'p-human',
        'entity': {'entityId': 'e-neuer', 'name': 'نوير'},
      },
    ],
    'readings': [
      {
        'participantId': 'p-human',
        'guesses': [radarReadOwn(), radarReadOwn(guessNo: 2)],
      },
      {
        'participantId': 'p-bot',
        'guesses': [radarReadOwn()],
      },
    ],
    'bestHits': {'p-human': 5, 'p-bot': 4},
  },
  'points': [
    for (final id in winners) {'participantId': id, 'points': 1},
  ],
  'scores': [
    {'participantId': 'p-human', 'score': winners.contains('p-human') ? 1 : 0},
    {'participantId': 'p-bot', 'score': winners.contains('p-bot') ? 1 : 0},
  ],
};
