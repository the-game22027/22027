/// `HIGH_PRESS` payloads as the server sends them (`08` §20, `WEBSOCKET.md`).
library;

const realMadridCard = {
  'cardId': 'club:Q8682',
  'group': 'CLUB',
  'label': 'لعب في ريال مدريد',
};

const goalkeeperCard = {
  'cardId': 'pos:GK',
  'group': 'POSITION',
  'label': 'حارس مرمى',
};

/// `round:start` of round 1: Real Madrid as the base card, `p-human` on turn first.
Map<String, Object?> highPressRoundStart({List<Object?> burned = const []}) => {
  'roundNo': 1,
  'gameType': 'HIGH_PRESS',
  'base': realMadridCard,
  'pots': [6, 10, 16, 24, 34],
  'pot': 6,
  'maxDepth': 5,
  'claimMinDepth': 3,
  'claimsLeft': {'p-human': 1, 'p-bot': 1},
  'burned': burned,
  'firstTurnParticipantId': 'p-human',
};

/// `press:turn` of [participantId]; only the player on turn gets [cards].
Map<String, Object?> highPressTurn({
  String participantId = 'p-human',
  int depth = 1,
  int pot = 6,
  bool canChallenge = false,
  String turnDeadlineAt = '2026-11-12T10:00:12.000Z',
  List<Object?>? cards,
}) => {
  'roundNo': 1,
  'participantId': participantId,
  'depth': depth,
  'pot': pot,
  'canStack': true,
  'canChallenge': canChallenge,
  'canClaim': false,
  'turnDeadlineAt': turnDeadlineAt,
  'cards': ?cards,
};

/// `press:stacked`: `p-human` adds the goalkeeper card as the second card.
Map<String, Object?> goalkeeperStacked() => {
  'roundNo': 1,
  'participantId': 'p-human',
  'card': goalkeeperCard,
  'depth': 2,
  'pot': 10,
};
