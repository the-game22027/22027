/// Buzzer battles in each state of the artboards, built from server events like the socket's.
library;

import 'package:the_game/features/battles/engine/domain/events/battle_lifecycle_events.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/domain/reducers/battle_reducer.dart';

import '../../../support/battle_fixtures.dart';
import '../../../support/battle_state_helpers.dart';

const _clues = [
  'مين اللاعب',
  'اللي سجّل',
  'هاتريك',
  'في نهائي',
  'كأس العالم',
  'سنة 1966؟',
];

BattleState _found() => createBattleStateFromFound(
  event('battle:found', 1, buzzerFoundData()) as BattleFound,
);

/// One server event as the socket delivers it: its type and data.
typedef RawEvent = (String type, int seq, Map<String, Object?> data);

BattleState _stateOf(List<RawEvent> events) => applyAll(_found(), [
  for (final (type, seq, data) in events) event(type, seq, data),
]);

/// The `battle:found` of these battles, for a session fed through the socket.
Map<String, Object?> buzzerFoundData() => {
  'gameType': 'BUZZER',
  'mode': 'MATCHMAKING',
  'players': [humanPlayerJson, botPlayerJson],
  'youParticipantId': 'p-human',
  'config': {
    'roundCount': 3,
    'betweenRoundsMs': 3000,
    'answerWindowMs': 8000,
    'finalWindowMs': 5000,
  },
  'readyDeadlineAt': '2026-11-12T10:00:10.000Z',
};

/// Round 1 started with [shown] clues out.
List<RawEvent> revealingEvents({int shown = 3}) => [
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
      'gameType': 'BUZZER',
      'answerKind': 'PLAYER',
      'stepCount': 6,
    },
  ),
  for (var index = 1; index <= shown; index++)
    (
      'round:clue',
      3 + index,
      {
        'roundNo': 1,
        'index': index,
        'clue': _clues[index - 1],
        'nextClueAt': '2026-11-12T10:00:30.000Z',
        'pointsIfCorrect': 10 + 2 * (6 - index),
      },
    ),
];

List<RawEvent> buzzedEvents(String participantId) => [
  ...revealingEvents(),
  (
    'round:buzzed',
    7,
    {
      'roundNo': 1,
      'participantId': participantId,
      'answerDeadlineAt': '2026-11-12T10:00:06.000Z',
    },
  ),
];

/// [participantId] buzzed, said Pelé, and the reveal went on to a fourth clue.
List<RawEvent> wrongEvents(String participantId) => [
  ...buzzedEvents(participantId),
  (
    'round:wrong',
    8,
    {
      'roundNo': 1,
      'participantId': participantId,
      'timedOut': false,
      'answer': {'entityId': 'e-pele', 'name': 'بيليه'},
    },
  ),
  (
    'round:resumed',
    9,
    {'roundNo': 1, 'nextClueAt': '2026-11-12T10:00:30.000Z'},
  ),
  (
    'round:clue',
    10,
    {
      'roundNo': 1,
      'index': 4,
      'clue': _clues[3],
      'nextClueAt': '2026-11-12T10:00:30.000Z',
      'pointsIfCorrect': 14,
    },
  ),
];

/// Round 1 over: [winners] got it with the server's [points].
BattleState roundOver({
  List<String> winners = const ['p-human'],
  Map<String, int> points = const {'p-human': 16},
}) => _stateOf([
  ...revealingEvents(),
  (
    'round:result',
    7,
    {
      'roundNo': 1,
      'questionId': 'q-1',
      'winnerParticipantIds': winners,
      'reveal': {
        'steps': _clues,
        'answer': {'entityId': 'e-hurst', 'name': 'جيف هيرست'},
      },
      'points': [
        for (final entry in points.entries)
          {'participantId': entry.key, 'points': entry.value},
      ],
      'scores': [
        {'participantId': 'p-human', 'score': points['p-human'] ?? 0},
        {'participantId': 'p-bot', 'score': points['p-bot'] ?? 0},
      ],
    },
  ),
]);

BattleState revealingBuzzer() => _stateOf(revealingEvents());
BattleState buzzedBy(String participantId) =>
    _stateOf(buzzedEvents(participantId));
BattleState wrongBy(String participantId) =>
    _stateOf(wrongEvents(participantId));
