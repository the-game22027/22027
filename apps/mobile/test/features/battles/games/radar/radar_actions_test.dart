import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/battles/engine/domain/models/battle_command_result.dart';
import 'package:the_game/features/battles/engine/presentation/view_models/battle_session_view_model.dart';
import 'package:the_game/features/battles/games/radar/domain/models/radar_axis.dart';
import 'package:the_game/features/battles/games/radar/domain/models/radar_round.dart';
import 'package:the_game/features/battles/games/radar/presentation/actions/radar_actions.dart';

import '../../support/battle_fixtures.dart';
import '../../support/battle_session_harness.dart';
import 'radar_payloads.dart';

void main() {
  late BattleSessionHarness harness;
  late BattleSessionViewModel controller;

  setUp(() => harness = BattleSessionHarness());

  Future<RadarActions> startRound() async {
    final container = await harness.createContainer();
    controller = harness.controllerOf(container);
    await harness.receiveBattleFound(container);
    harness.socket.receive(
      'round:start',
      battleEnvelope('round:start', 2, radarRoundStart()),
    );
    await pumpEventQueue();
    addTearDown(container.dispose);
    return RadarActions(controller);
  }

  RadarRound roundOf(RadarActions _) => controller.currentRound! as RadarRound;

  test(
    'hide sends the card index with the round number and shows as yours',
    () async {
      final actions = await startRound();

      await actions.hideCard(1);

      final (event, payload) = harness.socket.sentCommands.last;
      expect(event, 'radar:hide');
      expect(payload['card'], 1);
      expect(payload['roundNo'], 1);
      final round = roundOf(actions);
      expect(round.hidden?.entity.name, 'نوير');
      expect(round.hiddenBy, contains('p-human'));
    },
  );

  test('a refused hide changes nothing', () async {
    final actions = await startRound();
    harness.socket.answerCommand = (_, _) =>
        const BattleCommandRejected('ALREADY_HID');

    await actions.hideCard(0);

    expect(roundOf(actions).hidden, isNull);
  });

  test(
    'a guess sends the typed text and says what the server answered',
    () async {
      final actions = await startRound();
      Map<String, Object?> ack(String result) => {
        'accepted': true,
        'data': {'result': result, 'guessesLeft': 7},
      };

      harness.socket.answerCommand = (_, _) =>
          BattleCommandAccepted(ack('READ'));
      expect(await actions.guessPlayer('دروجبا'), RadarGuessOutcome.read);
      final (event, payload) = harness.socket.sentCommands.last;
      expect(event, 'radar:guess');
      expect(payload['answer'], {'text': 'دروجبا'});

      harness.socket.answerCommand = (_, _) =>
          BattleCommandAccepted(ack('FOUND'));
      expect(await actions.guessPlayer('ماني'), RadarGuessOutcome.found);

      harness.socket.answerCommand = (_, _) =>
          BattleCommandAccepted(ack('NOT_IN_RECORDS'));
      expect(await actions.guessPlayer('لاعب'), RadarGuessOutcome.notInRecords);
    },
  );

  test('a refused guess says why', () async {
    final actions = await startRound();
    for (final (code, outcome) in const [
      ('UNKNOWN_PLAYER', RadarGuessOutcome.unknownPlayer),
      ('ALREADY_GUESSED', RadarGuessOutcome.alreadyGuessed),
      ('NO_GUESSES_LEFT', RadarGuessOutcome.refused),
      ('ROUND_CLOSED', RadarGuessOutcome.refused),
    ]) {
      harness.socket.answerCommand = (_, _) => BattleCommandRejected(code);
      expect(await actions.guessPlayer('x'), outcome, reason: code);
    }
  });

  test(
    'the scout keeps the one tile the server revealed and spends the scout',
    () async {
      final actions = await startRound();
      harness.socket.answerCommand = (_, _) => const BattleCommandAccepted({
        'accepted': true,
        'data': {
          'axis': 'NATION',
          'value': {'label': 'السنغال'},
        },
      });

      await actions.useScout();

      expect(harness.socket.sentCommands.last.$1, 'radar:scout');
      final round = roundOf(actions);
      expect(round.scoutsLeft, 0);
      expect(round.scout?.axis, RadarAxis.nation);
      expect(round.scout?.value.text, 'السنغال');
    },
  );
}
