import '../../support/battle_fixtures.dart';

const exclusiveLists = [
  {'title': 'الفايزين بالكرة الذهبية', 'answerCount': 14},
  {'title': 'هدافو الدوري', 'answerCount': 9},
  {'title': 'مدربو دوري الأبطال', 'answerCount': 23},
];

Map<String, Object?> exclusiveRoundStart({int roundNo = 2}) => {
  'roundNo': roundNo,
  'gameType': 'EXCLUSIVE',
  'captainId': 'p-bot',
  'order': ['p-human', 'p-bot', 'p-third'],
  'lists': exclusiveLists,
  'pickDeadlineAt': '2026-11-12T10:00:10.000Z',
};

Map<String, Object?> exclusivePicked({int roundNo = 2, bool auto = false}) => {
  'roundNo': roundNo,
  'list': 0,
  'title': 'الفايزين بالكرة الذهبية',
  'answerCount': 14,
  'auto': auto,
  'slots': 3,
  'readSlot': 2,
  'readsPerRound': 1,
  'writeDeadlineAt': '2026-11-12T10:00:35.000Z',
};

/// The reveal of §9b: a clash, an exclusive, a burned one, a wrong name and a read that hit.
const exclusiveRevealJson = {
  'list': 0,
  'title': 'الفايزين بالكرة الذهبية',
  'rows': [
    {
      'kind': 'CLASH',
      'entity': {'name': 'ميسي'},
      'participantIds': ['p-human', 'p-bot'],
      'points': {'p-human': 0, 'p-bot': 0},
    },
    {
      'kind': 'EXCLUSIVE',
      'entity': {'name': 'نيدفيد'},
      'participantIds': ['p-human'],
      'points': {'p-human': 2},
    },
    {
      'kind': 'BURNED',
      'entity': {'name': 'رونالدينيو'},
      'participantIds': ['p-third'],
      'points': {'p-third': 0},
    },
    {
      'kind': 'WRONG',
      'participantIds': ['p-bot'],
      'points': {'p-bot': -1},
    },
    {
      'kind': 'READ_HIT',
      'entity': {'name': 'رونالدينيو'},
      'participantIds': ['p-human'],
      'targetId': 'p-third',
      'points': {'p-human': 3},
    },
  ],
  'unsaid': [
    {'name': 'أوين'},
    {'name': 'كاكا'},
  ],
  'nextRoundAt': '2026-11-12T10:00:50.000Z',
};

Map<String, Object?> exclusiveRoundResult({int roundNo = 2}) => {
  'roundNo': roundNo,
  'questionId': 'q-1',
  'winnerParticipantIds': ['p-human'],
  'reveal': exclusiveRevealJson,
  'points': [
    {'participantId': 'p-human', 'points': 5},
    {'participantId': 'p-bot', 'points': -1},
  ],
  'scores': [
    {'participantId': 'p-human', 'score': 5},
    {'participantId': 'p-bot', 'score': -1},
  ],
};

/// A `battle:snapshot` of an EXCLUSIVE battle with [currentRound] as its round.
Map<String, Object?> exclusiveSnapshot(Map<String, Object?> currentRound) => {
  'status': 'IN_PROGRESS',
  'gameType': 'EXCLUSIVE',
  'mode': 'ROOM',
  'players': [humanPlayerJson, botPlayerJson],
  'currentRound': currentRound,
  'rounds': <Object>[],
  'scores': <Object>[],
  'seq': 9,
};
