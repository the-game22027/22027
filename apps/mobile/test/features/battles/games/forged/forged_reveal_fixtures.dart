import 'package:the_game/core/models/entity_ref.dart';
import 'package:the_game/features/battles/engine/domain/events/battle_flow_events.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_results.dart';
import 'package:the_game/features/battles/games/forged/domain/models/forged_card.dart';

import 'forged_screen_fixtures.dart';

Map<String, Object?> _ref(EntityRef ref) => {
  'entityId': ref.entityId,
  'name': ref.name,
};

Map<String, Object?> _side(ForgedLineup lineup) => {
  'starters': [
    for (final starter in lineup.starters)
      {
        'slotId': starter.slotId,
        'player': _ref(starter.player),
        'shirtNumber': null,
        'line': starter.line,
        'captain': starter.isCaptain,
      },
  ],
  'bench': [for (final player in lineup.bench) _ref(player)],
};

/// [card] as `round:result` sends it (`WEBSOCKET.md` §4.3, `ForgedCard`).
Map<String, Object?> forgedCardJson(ForgedCard card) => {
  'title': card.title,
  'date': null,
  'home': _ref(card.home),
  'away': _ref(card.away),
  'score': {
    'home': card.homeGoals,
    'away': card.awayGoals,
    'extraTime': card.isExtraTime,
    'shootout': null,
  },
  'goals': [
    for (final goal in card.goals)
      {
        'minute': goal.minute,
        'team': goal.team == ForgedTeam.home ? 'HOME' : 'AWAY',
        'scorer': _ref(goal.scorer),
        'assist': goal.assist == null ? null : _ref(goal.assist!),
        'penalty': goal.isPenalty,
        'ownGoal': goal.isOwnGoal,
      },
  ],
  'lineups': {'home': _side(card.homeLineup), 'away': _side(card.awayLineup)},
};

/// A round's reveal. Karim put Isco in the XI instead of Khedira on your card; you forged Di
/// María's assist to Isco on his. [found]: you accused Khedira's slot and named him (+3);
/// otherwise you accused Modrić's assist and Karim's lie got through (+2 for him). Karim
/// accused Benzema, so your lie got through too (+2 for you).
RoundEnded buildForgedRevealEnded({
  required bool isArabic,
  required bool found,
}) {
  final card = forgedSampleCard(isArabic);
  final isco = forgedName('H-bench-1', isArabic, const ('إيسكو', 'Isco'));
  final khedira = card.homeLineup.starters[5].player;
  return RoundEnded(
    serverTime: DateTime.utc(2026, 11, 12, 10, 1),
    battleId: 'b-forged',
    seq: 18,
    roundNo: 1,
    questionId: 'q-forged-1',
    winnerParticipantIds: found ? const ['p-human'] : const ['p-bot'],
    reveal: {
      'cards': [
        {
          'investigatorId': 'p-human',
          'forgerId': 'p-bot',
          'card': forgedCardJson(card),
          'forged': {
            'slotId': 'H5',
            'part': 'LINEUP',
            'lie': _ref(isco),
            'auto': false,
            'truth': _ref(khedira),
          },
          'verdict': found
              ? {'kind': 'ACCUSE', 'slotId': 'H5', 'truth': _ref(khedira)}
              : {'kind': 'ACCUSE', 'slotId': 'G1A', 'truth': null},
          'outcome': found ? 'FOUND_AND_NAMED' : 'FOOLED',
          'points': found
              ? {'p-human': 3, 'p-bot': 0}
              : {'p-human': 0, 'p-bot': 2},
        },
        {
          'investigatorId': 'p-bot',
          'forgerId': 'p-human',
          'card': forgedCardJson(card),
          'forged': {
            'slotId': 'G2A',
            'part': 'GOALS',
            'lie': _ref(isco),
            'auto': false,
            'truth': _ref(card.homeLineup.starters[7].player),
          },
          'verdict': {'kind': 'ACCUSE', 'slotId': 'H9', 'truth': null},
          'outcome': 'FOOLED',
          'points': {'p-bot': 0, 'p-human': 2},
        },
      ],
    },
    pointsByParticipant: found
        ? const {'p-human': 5, 'p-bot': 0}
        : const {'p-human': 2, 'p-bot': 2},
    scores: [
      ParticipantScore(participantId: 'p-human', score: found ? 5 : 2),
      ParticipantScore(participantId: 'p-bot', score: found ? 0 : 2),
    ],
  );
}
