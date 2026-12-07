/// `FORGED` payloads as the server sends them (`08` §26, `WEBSOCKET.md` §8f).
library;

Map<String, Object?> forgedRef(String id, String name) => {
  'entityId': id,
  'name': name,
};

Map<String, Object?> forgedSide(String prefix, String team) => {
  'starters': [
    for (var index = 0; index < 11; index++)
      {
        'slotId': '$prefix$index',
        'player': forgedRef('$team-$index', '$team $index'),
        'shirtNumber': index + 1,
        'line': index == 0
            ? 'GK'
            : index < 5
            ? 'DEF'
            : index < 8
            ? 'MID'
            : 'FWD',
        'captain': index == 4,
      },
  ],
  'bench': [forgedRef('$team-bench', '$team bench')],
};

/// The 2019 final: Salah's penalty, then Origi from Robertson.
Map<String, Object?> forgedCard({String origi = 'أوريجي'}) => {
  'title': 'نهائي دوري أبطال أوروبا 2018-19',
  'date': '2019-06-01',
  'home': forgedRef('tot', 'توتنهام'),
  'away': forgedRef('liv', 'ليفربول'),
  'score': {'home': 0, 'away': 2, 'extraTime': false, 'shootout': null},
  'goals': [
    {
      'minute': 2,
      'team': 'AWAY',
      'scorer': forgedRef('salah', 'صلاح'),
      'assist': null,
      'penalty': true,
      'ownGoal': false,
    },
    {
      'minute': 87,
      'team': 'AWAY',
      'scorer': forgedRef('origi', origi),
      'assist': forgedRef('robertson', 'روبرتسون'),
      'penalty': false,
      'ownGoal': false,
    },
  ],
  'lineups': {'home': forgedSide('H', 'tot'), 'away': forgedSide('A', 'liv')},
};

Map<String, Object?> forgedRoundStart() => {
  'roundNo': 1,
  'gameType': 'FORGED',
  'toolsLeft': {'cleanBluff': 1, 'lens': 1},
  'pointValues': {
    'foundAndNamed': 3,
    'foundOnly': 1,
    'fooled': 2,
    'cleanCalled': 3,
  },
};

Map<String, Object?> forgedForge() => {
  'roundNo': 1,
  'card': forgedCard(),
  'forgeableSlotIds': ['G0S', 'G1S', 'G1A', 'H1', 'HC', 'AC'],
  'forgeDeadlineAt': '2026-12-05T12:00:25.000Z',
};

Map<String, Object?> forgedProgress(String phase, List<String> done) => {
  'roundNo': 1,
  'phase': phase,
  'doneParticipantIds': done,
};

Map<String, Object?> forgedInvestigate() => {
  'roundNo': 1,
  'card': forgedCard(origi: 'هندرسون'),
  'investigateDeadlineAt': '2026-12-05T12:01:00.000Z',
};
