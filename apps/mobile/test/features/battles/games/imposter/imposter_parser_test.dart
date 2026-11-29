import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/features/battles/engine/data/parsers/battle_event_parser.dart';
import 'package:the_game/features/battles/games/imposter/domain/events/imposter_events.dart';

import '../../support/battle_fixtures.dart';

void main() {
  test(
    'imposter events read the secret (never the imposter\'s), turns, clues with a missed turn, the vote and the reveal',
    () {
      expect(findGameTypeByCode('IMPOSTER'), GameType.imposter);
      expect(convertGameTypeToCode(GameType.imposter), 'IMPOSTER');

      final started =
          (parseBattleServerEvent(
                'round:start',
                battleEnvelope('round:start', 2, {
                  'roundNo': 1,
                  'gameType': 'IMPOSTER',
                  'order': ['p-human', 'p-bot'],
                  'clueRounds': 2,
                  'maxClueLength': 40,
                  'isImposter': false,
                  'secret': {'entityId': 'e-messi', 'name': 'Messi'},
                }),
              )
              as ImposterRoundStarted);
      expect(started.order, ['p-human', 'p-bot']);
      expect(started.isImposter, isFalse);
      expect(started.secret?.name, 'Messi');

      final asImposter =
          (parseBattleServerEvent(
                'round:start',
                battleEnvelope('round:start', 2, {
                  'roundNo': 1,
                  'gameType': 'IMPOSTER',
                  'order': ['p-human', 'p-bot'],
                  'clueRounds': 2,
                  'maxClueLength': 40,
                  'isImposter': true,
                }),
              )
              as ImposterRoundStarted);
      expect(asImposter.isImposter, isTrue);
      expect(asImposter.secret, isNull);

      final turn =
          (parseBattleServerEvent(
                'imposter:turn',
                battleEnvelope('imposter:turn', 3, {
                  'roundNo': 1,
                  'participantId': 'p-bot',
                  'clueRound': 2,
                  'clueDeadlineAt': '2026-11-12T10:00:20.000Z',
                }),
              )
              as ImposterTurnStarted);
      expect(turn.turn.participantId, 'p-bot');
      expect(turn.turn.clueRound, 2);
      expect(turn.turn.clueDeadlineAt, DateTime.utc(2026, 11, 12, 10, 0, 20));

      final clue =
          (parseBattleServerEvent(
                'imposter:clue',
                battleEnvelope('imposter:clue', 4, {
                  'roundNo': 1,
                  'participantId': 'p-human',
                  'clueRound': 1,
                  'text': 'Argentina, number 10',
                }),
              )
              as ImposterClueGiven);
      expect(clue.clue.text, 'Argentina, number 10');
      final missed =
          (parseBattleServerEvent(
                'imposter:clue',
                battleEnvelope('imposter:clue', 5, {
                  'roundNo': 1,
                  'participantId': 'p-bot',
                  'clueRound': 1,
                  'text': null,
                }),
              )
              as ImposterClueGiven);
      expect(missed.clue.text, isNull);

      final open =
          (parseBattleServerEvent(
                'imposter:vote-open',
                battleEnvelope('imposter:vote-open', 6, {
                  'roundNo': 1,
                  'voteDeadlineAt': '2026-11-12T10:01:00.000Z',
                }),
              )
              as ImposterVoteOpened);
      expect(open.voteDeadlineAt, DateTime.utc(2026, 11, 12, 10, 1));
      final voted =
          (parseBattleServerEvent(
                'imposter:voted',
                battleEnvelope('imposter:voted', 7, {
                  'roundNo': 1,
                  'participantId': 'p-human',
                }),
              )
              as ImposterVoted);
      expect(voted.participantId, 'p-human');

      final revealed =
          (parseBattleServerEvent(
                'imposter:revealed',
                battleEnvelope('imposter:revealed', 8, {
                  'roundNo': 1,
                  'imposterId': 'p-bot',
                  'votes': {'p-human': 'p-bot', 'p-bot': null},
                  'caught': true,
                  'guessDeadlineAt': '2026-11-12T10:01:15.000Z',
                }),
              )
              as ImposterRevealed);
      expect(revealed.imposterId, 'p-bot');
      expect(revealed.votes, {'p-human': 'p-bot', 'p-bot': null});
      expect(revealed.isCaught, isTrue);
      expect(revealed.guessDeadlineAt, DateTime.utc(2026, 11, 12, 10, 1, 15));
    },
  );
}
