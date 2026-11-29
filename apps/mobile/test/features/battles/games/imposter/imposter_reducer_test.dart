import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/battles/engine/data/parsers/battle_snapshot_reader.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/games/imposter/domain/models/imposter_round.dart';

import '../../support/battle_fixtures.dart';
import '../../support/battle_state_helpers.dart';

void main() {
  group('an imposter round', () {
    Map<String, Object?> start({required bool isImposter}) => {
      'roundNo': 1,
      'gameType': 'IMPOSTER',
      'order': ['p-human', 'p-bot'],
      'clueRounds': 1,
      'maxClueLength': 40,
      'isImposter': isImposter,
      if (!isImposter) 'secret': {'entityId': 'e-messi', 'name': 'Messi'},
    };

    BattleState playClues({required bool isImposter}) =>
        applyAll(foundBattle(), [
          event('round:start', 2, start(isImposter: isImposter)),
          event('imposter:turn', 3, {
            'roundNo': 1,
            'participantId': 'p-human',
            'clueRound': 1,
            'clueDeadlineAt': '2026-11-12T10:00:20.000Z',
          }),
          event('imposter:clue', 4, {
            'roundNo': 1,
            'participantId': 'p-human',
            'clueRound': 1,
            'text': 'Argentina',
          }),
          event('imposter:clue', 5, {
            'roundNo': 1,
            'participantId': 'p-bot',
            'clueRound': 1,
            'text': null,
          }),
        ]);

    test('the imposter never has the secret; everyone else does', () {
      final imposter =
          playClues(isImposter: true).currentRound! as ImposterRound;
      expect(imposter.isImposter, isTrue);
      expect(imposter.secret, isNull);
      final other = playClues(isImposter: false).currentRound! as ImposterRound;
      expect(other.secret?.name, 'Messi');
    });

    test('clues arrive in order, a missed turn is kept as no clue', () {
      final round = playClues(isImposter: false).currentRound! as ImposterRound;
      expect(round.phase, ImposterPhase.clues);
      expect(round.turn?.participantId, 'p-human');
      expect(round.clues.map((clue) => clue.text), ['Argentina', null]);
    });

    test('votes show who voted, not for whom, until the reveal', () {
      final voting = applyAll(playClues(isImposter: false), [
        event('imposter:vote-open', 6, {
          'roundNo': 1,
          'voteDeadlineAt': '2026-11-12T10:01:00.000Z',
        }),
        event('imposter:voted', 7, {'roundNo': 1, 'participantId': 'p-bot'}),
        event('imposter:voted', 8, {'roundNo': 1, 'participantId': 'p-bot'}),
      ]);
      final round = voting.currentRound! as ImposterRound;
      expect(round.phase, ImposterPhase.voting);
      expect(round.turn, isNull);
      expect(round.votedParticipantIds, ['p-bot']);
      expect(round.votes, isNull);
      expect(round.imposterId, isNull);
    });

    test(
      'a caught imposter opens the last guess; an escape closes the round',
      () {
        ImposterRound reveal({required bool caught}) =>
            applyAll(playClues(isImposter: false), [
                  event('imposter:revealed', 6, {
                    'roundNo': 1,
                    'imposterId': 'p-bot',
                    'votes': {
                      'p-human': caught ? 'p-bot' : 'p-human',
                      'p-bot': null,
                    },
                    'caught': caught,
                    if (caught) 'guessDeadlineAt': '2026-11-12T10:01:15.000Z',
                  }),
                ]).currentRound!
                as ImposterRound;

        final caught = reveal(caught: true);
        expect(caught.phase, ImposterPhase.guessing);
        expect(caught.imposterId, 'p-bot');
        expect(caught.guessDeadlineAt, DateTime.utc(2026, 11, 12, 10, 1, 15));
        final escaped = reveal(caught: false);
        expect(escaped.phase, ImposterPhase.closed);
        expect(escaped.guessDeadlineAt, isNull);
      },
    );

    test(
      'a snapshot restores the secret, the clues, who voted and my vote',
      () {
        final restored = applyBattleSnapshot(foundBattle(), {
          'status': 'IN_PROGRESS',
          'gameType': 'IMPOSTER',
          'mode': 'ROOM',
          'players': [humanPlayerJson, botPlayerJson],
          'currentRound': {
            'roundNo': 1,
            'order': ['p-human', 'p-bot'],
            'clueRounds': 1,
            'maxClueLength': 40,
            'phase': 'VOTING',
            'isImposter': false,
            'secret': {'entityId': 'e-messi', 'name': 'Messi'},
            'turn': null,
            'clues': [
              {'participantId': 'p-human', 'clueRound': 1, 'text': 'Argentina'},
              {'participantId': 'p-bot', 'clueRound': 1, 'text': null},
            ],
            'voted': ['p-bot'],
            'myVote': 'p-bot',
            'voteDeadlineAt': '2026-11-12T10:01:00.000Z',
          },
          'rounds': <Object>[],
          'scores': <Object>[],
          'seq': 9,
        });
        final round = restored.currentRound! as ImposterRound;
        expect(round.phase, ImposterPhase.voting);
        expect(round.secret?.name, 'Messi');
        expect(round.clues, hasLength(2));
        expect(round.votedParticipantIds, ['p-bot']);
        expect(round.yourVote, 'p-bot');
        expect(round.votes, isNull);
      },
    );
  });
}
