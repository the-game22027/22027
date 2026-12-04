Map<String, Object?> whoHoldsCond(String id, String kind, String label) => {
  'id': id,
  'kind': kind,
  'label': label,
};

List<Map<String, Object?>> whoHoldsClosedTiles() => [
  {'axis': 'NATION', 'open': false},
  {'axis': 'POSITION', 'open': false},
  {'axis': 'BORN', 'open': false},
  {'axis': 'UCL', 'open': false},
  {'axis': 'WORLD_CUP', 'open': false},
  {'axis': 'BALLON_DOR', 'open': false},
  {'axis': 'HIDDEN_CONDITION', 'open': false},
];

List<Map<String, Object?>> whoHoldsOwnerTiles() => [
  {
    'axis': 'NATION',
    'open': false,
    'value': {'label': 'فرنسا'},
  },
  {
    'axis': 'POSITION',
    'open': false,
    'value': {'label': 'وسط'},
  },
  {
    'axis': 'BORN',
    'open': false,
    'value': {'number': 1972},
  },
  {
    'axis': 'UCL',
    'open': false,
    'value': {'number': 1},
  },
  {
    'axis': 'WORLD_CUP',
    'open': false,
    'value': {'label': 'بطل'},
  },
  {
    'axis': 'BALLON_DOR',
    'open': false,
    'value': {'number': 1},
  },
  {
    'axis': 'HIDDEN_CONDITION',
    'open': false,
    'value': {'label': 'كسب الكرة الذهبية'},
  },
];

Map<String, Object?> whoHoldsRoundStart({int roundNo = 1}) => {
  'roundNo': roundNo,
  'gameType': 'WHO_HOLDS',
  'phase': 'PICKING',
  'hostParticipantId': 'p-human',
  'pickDeadlineAt': '2026-12-04T12:01:00.000Z',
  'flipMs': 5000,
  'starAt': 15,
  'wrongLockMs': 4000,
  'seats': [
    {'participantId': 'p-human', 'state': 'PICKING'},
    {'participantId': 'p-bot', 'state': 'PICKING'},
    {'participantId': 'p-third', 'state': 'PICKING'},
  ],
};

Map<String, Object?> whoHoldsConditions({
  int roundNo = 1,
  bool repick = false,
}) => {
  'roundNo': roundNo,
  'conditions': [
    whoHoldsCond('club:juventus', 'club', 'لعب في يوفنتوس'),
    whoHoldsCond('honour:ballon-dor', 'honour', 'كسب الكرة الذهبية'),
  ],
  'broader': 0,
  'deadlineAt': repick
      ? '2026-12-04T12:02:20.000Z'
      : '2026-12-04T12:01:00.000Z',
  'repick': repick,
};

Map<String, Object?> whoHoldsPublicCard({
  int roundNo = 1,
  String participantId = 'p-bot',
  int cardNo = 2,
  bool auto = false,
}) => {
  'roundNo': roundNo,
  'participantId': participantId,
  'cardNo': cardNo,
  'shown': whoHoldsCond('club:chelsea', 'club', 'لعب في تشيلسي'),
  'tiles': whoHoldsClosedTiles(),
  'auto': auto,
};

Map<String, Object?> whoHoldsOwnerCard({
  int roundNo = 1,
  String participantId = 'p-human',
  int cardNo = 1,
  bool auto = false,
}) => {
  'roundNo': roundNo,
  'participantId': participantId,
  'cardNo': cardNo,
  'entity': {'id': 'ent-zidane', 'name': 'زيدان'},
  'shown': whoHoldsCond('club:juventus', 'club', 'لعب في يوفنتوس'),
  'hidden': whoHoldsCond('honour:ballon-dor', 'honour', 'كسب الكرة الذهبية'),
  'tiles': whoHoldsOwnerTiles(),
  'auto': auto,
};

Map<String, Object?> whoHoldsRoundResult() => {
  'roundNo': 1,
  'questionId': 'q-1',
  'endReason': 'HOST_ENDED',
  'winnerParticipantIds': ['p-human'],
  'points': [
    {'participantId': 'p-human', 'points': 2},
    {'participantId': 'p-bot', 'points': 1},
    {'participantId': 'p-third', 'points': 0},
  ],
  'scores': [
    {'participantId': 'p-human', 'score': 2},
    {'participantId': 'p-bot', 'score': 1},
    {'participantId': 'p-third', 'score': 0},
  ],
  'reveal': {
    'cards': [
      {
        'participantId': 'p-human',
        'cardNo': 1,
        'entity': {'id': 'ent-zidane', 'name': 'زيدان'},
        'shown': whoHoldsCond('club:juventus', 'club', 'لعب في يوفنتوس'),
        'hidden': whoHoldsCond(
          'honour:ballon-dor',
          'honour',
          'كسب الكرة الذهبية',
        ),
      },
    ],
    'players': [
      {
        'participantId': 'p-human',
        'stars': 2,
        'points': 7,
        'named': 11,
        'survived': 1,
      },
      {
        'participantId': 'p-bot',
        'stars': 1,
        'points': 9,
        'named': 8,
        'survived': 0,
      },
      {
        'participantId': 'p-third',
        'stars': 0,
        'points': 4,
        'named': 4,
        'survived': 1,
      },
    ],
    'fastestCatch': {
      'guesserId': 'p-bot',
      'participantId': 'p-human',
      'entity': {'id': 'ent-zidane', 'name': 'زيدان'},
      'openTiles': 1,
    },
  },
};
