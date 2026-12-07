/// A `MatchSummary` body (API.md §5).
Map<String, Object?> buildMatchJson({
  String id = 'm-1',
  String status = 'FINISHED',
  bool predictable = false,
}) => {
  'id': id,
  'competition': {'id': 'c-1', 'name': 'Champions League', 'code': 'UCL'},
  'roundLabel': 'Round 5',
  'homeTeam': {
    'id': 't-1',
    'name': 'Atletico',
    'shortName': 'ATM',
    'crestUrl': null,
    'type': 'CLUB',
  },
  'awayTeam': {
    'id': 't-2',
    'name': 'Inter',
    'shortName': 'INT',
    'crestUrl': null,
    'type': 'CLUB',
  },
  'kickoffAt': '2026-11-24T19:45:00Z',
  'status': status,
  'score': {'home': 2, 'away': 1, 'decidedBy': 'REGULAR', 'penalties': null},
  'predictable': predictable,
};

/// A `Prediction` body (API.md §5).
Map<String, Object?> buildPredictionJson(int home, int away) => {
  'id': 'p-1',
  'matchId': 'm-1',
  'picks': [
    {'type': 'EXACT_SCORE', 'home': home, 'away': away},
  ],
  'revision': 1,
  'status': 'ACTIVE',
  'updatedAt': '2026-11-24T18:00:00Z',
  'locked': false,
  'isDouble': false,
};

/// A `GET /v1/prediction-week` body (API.md §6.4): Tuesday 24 November is today, so the week shows
/// today and tomorrow, with one match today.
Map<String, Object?> buildPredictionWeekJson({
  required Map<String, Object?> match,
  required Map<String, Object?> prediction,
}) => {
  'weekStartsOn': '2026-11-21',
  'today': '2026-11-24',
  'lastDay': '2026-11-25',
  'timezone': 'Africa/Cairo',
  'serverTime': '2026-11-24T18:00:00Z',
  'doubleMatchId': 'm-1',
  'days': [
    {
      'date': '2026-11-24',
      'matches': [
        {'match': match, 'prediction': prediction},
      ],
    },
    {'date': '2026-11-25', 'matches': <Object?>[]},
  ],
};
