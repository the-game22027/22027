import 'package:the_game/features/battles/engine/domain/events/battle_flow_events.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_results.dart';

RoundEnded buildHighPressResultEnded({
  required bool isArabic,
  required bool proven,
}) {
  final stack = [
    {
      'card': {
        'cardId': 'real',
        'group': 'CLUB',
        'label': isArabic ? 'لعب في ريال مدريد' : 'Played for Real Madrid',
      },
      'addedBy': null,
    },
    {
      'card': {
        'cardId': 'ucl',
        'group': 'HONOUR',
        'label': isArabic
            ? 'كسب دوري أبطال أوروبا (من 2014)'
            : 'Won UEFA Champions League (since 2014)',
      },
      'addedBy': 'p-human',
    },
    {
      'card': {
        'cardId': 'after90',
        'group': 'ERA',
        'label': isArabic ? 'مواليد بعد 1990' : 'Born after 1990',
      },
      'addedBy': 'p-bot',
    },
    {
      'card': {
        'cardId': 'pl',
        'group': 'LEAGUE',
        'label': isArabic
            ? 'لعب في الدوري الإنجليزي'
            : 'Played in the Premier League',
      },
      'addedBy': 'p-human',
    },
  ];
  return RoundEnded(
    serverTime: DateTime.utc(2026, 11, 12, 10, 1),
    battleId: 'b-press',
    seq: 18,
    roundNo: 2,
    questionId: 'q-press-2',
    winnerParticipantIds: [proven ? 'p-human' : 'p-bot'],
    reveal: {
      'outcome': proven ? 'PROVEN' : 'FAILED_PROOF',
      'stack': stack,
      'pot': 24,
      'proof': {
        'kind': proven ? 'CLAIM' : 'CHALLENGE',
        'callerId': proven ? 'p-human' : 'p-bot',
        'proverId': 'p-human',
        'result': proven ? 'RIGHT' : 'WRONG',
        'entity': {
          'entityId': proven ? 'courtois' : 'benzema',
          'name': proven
              ? (isArabic ? 'تيبو كورتوا' : 'Thibaut Courtois')
              : (isArabic ? 'كريم بنزيما' : 'Karim Benzema'),
        },
      },
      'checks': [
        {
          'cardId': 'real',
          'fits': true,
          'evidence': isArabic ? 'ريال مدريد 2018–' : 'Real Madrid 2018–',
        },
        {
          'cardId': 'ucl',
          'fits': true,
          'evidence': isArabic ? 'نهائي 2022، 2024' : 'Finals 2022, 2024',
        },
        {
          'cardId': 'after90',
          'fits': proven,
          'evidence': proven
              ? (isArabic ? 'مواليد 1992' : 'Born 1992')
              : (isArabic ? 'مواليد 1987' : 'Born 1987'),
        },
        {
          'cardId': 'pl',
          'fits': proven,
          if (proven)
            'evidence': isArabic ? 'تشيلسي 2014–2018' : 'Chelsea 2014–2018',
        },
      ],
      'examples': [
        {
          'entityId': 'rudiger',
          'name': isArabic ? 'أنطونيو روديجر' : 'Antonio Rudiger',
        },
      ],
    },
    pointsByParticipant: {'p-human': proven ? 24 : 0, 'p-bot': proven ? 0 : 24},
    scores: [
      ParticipantScore(participantId: 'p-human', score: proven ? 30 : 6),
      ParticipantScore(participantId: 'p-bot', score: proven ? 10 : 34),
    ],
  );
}
