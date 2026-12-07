import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/battles/engine/domain/models/battle_command_result.dart';
import 'package:the_game/features/battles/engine/presentation/view_models/battle_session_view_model.dart';
import 'package:the_game/features/battles/games/forged/domain/models/forged_card.dart';
import 'package:the_game/features/battles/games/forged/domain/models/forged_round.dart';
import 'package:the_game/features/battles/games/forged/presentation/actions/forged_actions.dart';

import '../../support/battle_fixtures.dart';
import '../../support/battle_session_harness.dart';
import 'forged_payloads.dart';

void main() {
  late BattleSessionHarness harness;
  late BattleSessionViewModel controller;

  setUp(() => harness = BattleSessionHarness());

  Future<ForgedActions> startRound() async {
    final container = await harness.createContainer();
    controller = harness.controllerOf(container);
    await harness.receiveBattleFound(container);
    harness.socket
      ..receive(
        'round:start',
        battleEnvelope('round:start', 2, forgedRoundStart()),
      )
      ..receive(
        'forged:forge',
        battleEnvelope('forged:forge', 3, forgedForge()),
      );
    await pumpEventQueue();
    addTearDown(container.dispose);
    return ForgedActions(controller);
  }

  ForgedRound round() => controller.currentRound! as ForgedRound;

  test('the round opens with the card going to your rival', () async {
    await startRound();
    expect(round().phase, ForgedPhase.forge);
    expect(round().forgeCard?.findNameOfSlot('G1A')?.name, 'روبرتسون');
    expect(round().cleanBluffsLeft, 1);
  });

  test(
    'the score is forged and accused with two numbers, never text',
    () async {
      final actions = await startRound();
      harness.socket.answerCommand = (_, _) => const BattleCommandAccepted({
        'accepted': true,
        'data': {
          'slotId': 'SC',
          'part': 'GOALS',
          'lie': {'entityId': 'SC', 'name': '3-2'},
        },
      });

      expect(await actions.forgeScore(3, 2), ForgedForgeOutcome.accepted);
      final (event, payload) = harness.socket.sentCommands.last;
      expect(event, 'forged:forge');
      expect(payload['slotId'], 'SC');
      expect(payload['lie'], {
        'score': {'home': 3, 'away': 2},
      });
      expect(round().myForge?.lie?.name, '3-2');

      await actions.accuseScore(0, 2);
      final (accuseEvent, accuse) = harness.socket.sentCommands.last;
      expect(accuseEvent, 'forged:accuse');
      expect(accuse['truth'], {
        'score': {'home': 0, 'away': 2},
      });
    },
  );

  test(
    'a forge sends the slot and the lie, and shows as yours once accepted',
    () async {
      final actions = await startRound();
      harness.socket.answerCommand = (_, _) => const BattleCommandAccepted({
        'accepted': true,
        'data': {
          'slotId': 'G1A',
          'part': 'GOALS',
          'lie': {'entityId': 'fabinho', 'name': 'فابينيو'},
        },
      });

      expect(
        await actions.forgeName('G1A', 'فابينيو'),
        ForgedForgeOutcome.accepted,
      );

      final (event, payload) = harness.socket.sentCommands.last;
      expect(event, 'forged:forge');
      expect(payload['slotId'], 'G1A');
      expect(payload['lie'], {'text': 'فابينيو'});
      expect(payload['roundNo'], 1);
      expect(round().myForge?.lie?.name, 'فابينيو');
      expect(round().myForge?.part, ForgedPart.goals);
    },
  );

  test('every forge refusal has its own outcome', () async {
    final actions = await startRound();
    const codes = {
      'CAPTAIN_CANNOT_BE_SWAPPED': ForgedForgeOutcome.captainCannotBeSwapped,
      'LIE_NOT_IN_MATCH': ForgedForgeOutcome.lieNotInMatch,
      'LIE_IS_THE_TRUTH': ForgedForgeOutcome.lieIsTheTruth,
      'NOT_FORGEABLE': ForgedForgeOutcome.notForgeable,
      'FORGE_WINDOW_CLOSED': ForgedForgeOutcome.refused,
    };
    for (final MapEntry(key: code, value: outcome) in codes.entries) {
      harness.socket.answerCommand = (_, _) => BattleCommandRejected(code);
      expect(await actions.forgeName('H1', 'x'), outcome, reason: code);
    }
    expect(round().myForge, isNull);
  });

  test('the clean bluff spends the tool and counts as your forge', () async {
    final actions = await startRound();
    await actions.sendCardClean();
    expect(harness.socket.sentCommands.last.$2['clean'], isTrue);
    expect(round().myForge?.isClean, isTrue);
    expect(round().cleanBluffsLeft, 0);
  });

  test(
    'the investigation brings your card, the lens and the verdict stay yours',
    () async {
      final actions = await startRound();
      harness.socket.receive(
        'forged:investigate',
        battleEnvelope('forged:investigate', 4, forgedInvestigate()),
      );
      await pumpEventQueue();
      expect(round().phase, ForgedPhase.investigate);
      expect(round().investigateCard?.findNameOfSlot('G1S')?.name, 'هندرسون');

      harness.socket.answerCommand = (_, _) => const BattleCommandAccepted({
        'accepted': true,
        'data': {'part': 'GOALS'},
      });
      expect(await actions.useLens(), ForgedPart.goals);
      expect(round().lensesLeft, 0);

      harness.socket.answerCommand = (_, _) =>
          const BattleCommandAccepted({'accepted': true});
      await actions.accuseName('G1S', 'أوريجي');
      final (event, payload) = harness.socket.sentCommands.last;
      expect(event, 'forged:accuse');
      expect(payload['slotId'], 'G1S');
      expect(payload['truth'], {'text': 'أوريجي'});
      expect(round().myVerdict, ForgedVerdictKind.accuse);
    },
  );
}
