import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/battles/engine/domain/models/battle_command_result.dart';
import 'package:the_game/features/battles/engine/presentation/view_models/battle_session_view_model.dart';
import 'package:the_game/features/battles/games/imposter/domain/models/imposter_round.dart';
import 'package:the_game/features/battles/games/imposter/presentation/actions/imposter_actions.dart';

import '../../support/battle_fixtures.dart';
import '../../support/battle_session_harness.dart';

void main() {
  late BattleSessionHarness harness;

  setUp(() => harness = BattleSessionHarness());

  test(
    'imposter clues, votes and guesses go out with the round number',
    () async {
      final container = await harness.createContainer();
      final controller = harness.controllerOf(container);

      await harness.receiveBattleFound(container);
      harness.socket.receive(
        'round:start',
        battleEnvelope('round:start', 2, {
          'roundNo': 1,
          'gameType': 'IMPOSTER',
          'order': ['p-human', 'p-bot'],
          'clueRounds': 1,
          'maxClueLength': 40,
          'isImposter': true,
        }),
      );
      await pumpEventQueue();

      await controller.imposter.giveClue('number 10');
      var (event, payload) = harness.socket.sentCommands.last;
      expect(event, 'imposter:clue');
      expect(payload['text'], 'number 10');
      expect(payload['roundNo'], 1);

      await controller.imposter.voteFor('p-bot');
      (event, payload) = harness.socket.sentCommands.last;
      expect(event, 'imposter:vote');
      expect(payload['participantId'], 'p-bot');

      await controller.imposter.guessSecret('Messi');
      (event, payload) = harness.socket.sentCommands.last;
      expect(event, 'imposter:guess');
      expect(payload['answer'], {'text': 'Messi'});
    },
  );

  test(
    'an accepted imposter vote becomes yours at once, a refused one changes nothing',
    () async {
      final container = await harness.createContainer();
      final controller = harness.controllerOf(container);

      await harness.receiveBattleFound(container);
      harness.socket.receive(
        'round:start',
        battleEnvelope('round:start', 2, {
          'roundNo': 1,
          'gameType': 'IMPOSTER',
          'order': ['p-human', 'p-bot', 'p-third'],
          'clueRounds': 1,
          'maxClueLength': 40,
          'isImposter': false,
          'secret': {'entityId': 'q1', 'name': 'Messi'},
        }),
      );
      await pumpEventQueue();
      ImposterRound currentRound() =>
          container.read(battleSessionProvider).battle!.currentRound!
              as ImposterRound;

      await controller.imposter.voteFor('p-bot');
      expect(currentRound().yourVote, 'p-bot');

      await controller.imposter.voteFor('p-third');
      expect(currentRound().yourVote, 'p-third');

      harness.socket.answerCommand = (_, _) =>
          const BattleCommandRejected('VOTE_CLOSED');
      await controller.imposter.voteFor('p-bot');
      expect(currentRound().yourVote, 'p-third');
    },
  );
}
