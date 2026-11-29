import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/domain/reducers/battle_reducer.dart';
import 'package:the_game/features/battles/games/high_press/domain/models/high_press_round.dart';
import 'package:the_game/features/battles/games/high_press/domain/models/press_card.dart';

import '../../support/battle_state_helpers.dart';
import 'high_press_payloads.dart';

void main() {
  BattleState startWithMyTurn() => applyAll(foundBattle(), [
    event('round:start', 2, highPressRoundStart()),
    event('press:turn', 3, highPressTurn(cards: [goalkeeperCard])),
  ]);

  BattleState playFirstCard() => applyAll(startWithMyTurn(), [
    event('press:stacked', 4, goalkeeperStacked()),
  ]);

  HighPressRound roundOf(BattleState state) =>
      state.currentRound! as HighPressRound;

  test(
    'the base card starts the stack, the first turn is the first mover, and my dealt cards show',
    () {
      final state = startWithMyTurn();
      final round = roundOf(state);

      expect(state.firstMoverParticipantId, 'p-human');
      expect(round.depth, 1);
      expect(round.stack.single.addedBy, isNull);
      expect(round.yourCards.single.cardId, 'pos:GK');
      expect(round.canStack, isTrue);
      expect(round.turnDeadlineAt, DateTime.utc(2026, 11, 12, 10, 0, 12));
    },
  );

  test('a stacked card raises the pot and takes my dealt cards away', () {
    final round = roundOf(playFirstCard());

    expect(round.depth, 2);
    expect(round.stack.last.addedBy, 'p-human');
    expect(round.pot, 10);
    expect(round.yourCards, isEmpty);
    expect(round.canStack, isFalse);
  });

  test('a stacked event replayed after a snapshot is not added twice', () {
    final again = applyBattleEvent(
      playFirstCard(),
      event('press:stacked', 5, goalkeeperStacked()),
    );

    expect(roundOf(again).depth, 2);
  });

  test(
    'the other player\'s turn carries no cards for me; «أثبت!» starts the proof',
    () {
      final proving = applyAll(playFirstCard(), [
        event(
          'press:turn',
          5,
          highPressTurn(
            participantId: 'p-bot',
            depth: 2,
            pot: 10,
            canChallenge: true,
            turnDeadlineAt: '2026-11-12T10:00:24.000Z',
          ),
        ),
        event('press:prove-started', 6, {
          'roundNo': 1,
          'kind': 'CHALLENGE',
          'callerId': 'p-bot',
          'proverId': 'p-human',
          'pot': 10,
          'proveDeadlineAt': '2026-11-12T10:00:39.000Z',
        }),
      ]);
      final round = roundOf(proving);

      expect(round.phase, HighPressPhase.proving);
      expect(round.proof?.proverId, 'p-human');
      expect(round.proof?.kind, PressProofKind.challenge);
      expect(round.turnDeadlineAt, isNull);
      expect(round.proveDeadlineAt, DateTime.utc(2026, 11, 12, 10, 0, 39));
      expect(round.yourCards, isEmpty);
    },
  );
}
