/// Buzzer battles in each state of the artboards, built from server events like the socket's.
library;

import 'package:the_game/features/battles/engine/domain/events/battle_lifecycle_events.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/domain/reducers/battle_reducer.dart';

import '../../../support/battle_fixtures.dart';
import '../../../support/battle_state_helpers.dart';
import 'buzzer_sample_clues.dart';

BattleState _found() => createBattleStateFromFound(
  event('battle:found', 1, buzzerFoundData()) as BattleFound,
);

/// One server event as the socket delivers it: its type and data.
typedef RawEvent = (String type, int seq, Map<String, Object?> data);

BattleState stateOf(List<RawEvent> events) => applyAll(_found(), [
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
    'revealIntervalMs': 1800,
  },
  'readyDeadlineAt': '2026-11-12T10:00:10.000Z',
};

/// Round 1 started with [shown] of [clues] out.
List<RawEvent> revealingEvents({
  int shown = 3,
  List<String> clues = hurstClues,
  String answerKind = 'PLAYER',
}) => [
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
      'answerKind': answerKind,
      'stepCount': clues.length,
    },
  ),
  for (var index = 1; index <= shown; index++) clueEvent(index, clues: clues),
];

/// `round:clue` [index] (1-based) of round 1, worth 10 + 2 per step still hidden.
RawEvent clueEvent(int index, {List<String> clues = hurstClues}) => (
  'round:clue',
  3 + index,
  {
    'roundNo': 1,
    'index': index,
    'clue': clues[index - 1],
    'nextClueAt': '2026-11-12T10:00:30.000Z',
    'pointsIfCorrect': 10 + 2 * (clues.length - index),
  },
);

/// `round:buzzed` of round 1 for [participantId], after three clues.
RawEvent buzzedEvent(String participantId) => (
  'round:buzzed',
  7,
  {
    'roundNo': 1,
    'participantId': participantId,
    'answerDeadlineAt': '2026-11-12T10:00:06.000Z',
  },
);

List<RawEvent> buzzedEvents(String participantId) => [
  ...revealingEvents(),
  buzzedEvent(participantId),
];

/// `round:wrong` of [participantId]: they said Pelé.
RawEvent wrongEvent(String participantId) => (
  'round:wrong',
  8,
  {
    'roundNo': 1,
    'participantId': participantId,
    'timedOut': false,
    'answer': {'entityId': 'e-pele', 'name': 'بيليه'},
  },
);

/// [participantId] buzzed, said Pelé, and the reveal went on to a fourth clue.
List<RawEvent> wrongEvents(String participantId) => [
  ...buzzedEvents(participantId),
  wrongEvent(participantId),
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
      'clue': hurstClues[3],
      'nextClueAt': '2026-11-12T10:00:30.000Z',
      'pointsIfCorrect': 14,
    },
  ),
];

BattleState revealingBuzzer({int shown = 3, List<String> clues = hurstClues}) =>
    stateOf(revealingEvents(shown: shown, clues: clues));
BattleState buzzedBy(String participantId) =>
    stateOf(buzzedEvents(participantId));
BattleState wrongBy(String participantId) =>
    stateOf(wrongEvents(participantId));
