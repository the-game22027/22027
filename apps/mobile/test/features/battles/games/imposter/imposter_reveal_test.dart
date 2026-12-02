import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/battles/engine/domain/events/battle_flow_events.dart';
import 'package:the_game/features/battles/games/imposter/domain/models/imposter_reveal.dart';

RoundEnded buildImposterEnded(Map<String, Object?> reveal) => RoundEnded(
  serverTime: DateTime.utc(2026, 11, 12, 10, 3),
  battleId: 'b-1',
  seq: 50,
  roundNo: 1,
  questionId: 'q-secret',
  winnerParticipantIds: const [],
  reveal: reveal,
  pointsByParticipant: const {'p-1': 1, 'p-3': 1},
  scores: const [],
);

void main() {
  test('reads a caught imposter, the votes, the guess and the clues', () {
    final reveal = tryReadImposterReveal(
      buildImposterEnded({
        'secret': {'entityId': 'salah', 'name': 'محمد صلاح'},
        'imposterId': 'p-3',
        'votes': {'p-1': 'p-3', 'p-2': 'p-3', 'p-3': 'p-1', 'p-4': null},
        'caught': true,
        'guess': {'right': false},
        'clues': [
          {'participantId': 'p-3', 'clueRound': 1, 'text': 'جناح سريع'},
          {'participantId': 'p-4', 'clueRound': 1, 'text': null},
        ],
      }),
    )!;
    expect(reveal.secret.name, 'محمد صلاح');
    expect(reveal.imposterId, 'p-3');
    expect(reveal.countVotesFor('p-3'), 2);
    expect(reveal.votes['p-4'], isNull);
    expect(reveal.isCaught, isTrue);
    expect(reveal.isGuessRight, isFalse);
    expect(reveal.clues.last.text, isNull);
    expect(reveal.pointsByParticipant['p-1'], 1);
  });

  test('an imposter who escaped has no guess', () {
    final reveal = tryReadImposterReveal(
      buildImposterEnded({
        'secret': {'entityId': 'salah', 'name': 'محمد صلاح'},
        'imposterId': 'p-3',
        'votes': <String, Object?>{},
        'caught': false,
        'guess': null,
        'clues': <Object>[],
      }),
    )!;
    expect(reveal.isCaught, isFalse);
    expect(reveal.isGuessRight, isNull);
  });

  test("another game's reveal is not an imposter round", () {
    expect(
      tryReadImposterReveal(buildImposterEnded({'rooms': <Object>[]})),
      isNull,
    );
  });
}
