import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/domain/reducers/battle_reducer.dart';
import 'package:the_game/features/battles/games/radar/domain/models/radar_round.dart';

import '../../support/battle_state_helpers.dart';
import 'radar_payloads.dart';

void main() {
  BattleState started() =>
      applyAll(foundBattle(), [event('round:start', 2, radarRoundStart())]);

  BattleState hunting() => applyAll(started(), [
    event('radar:hidden', 3, radarHidden('p-human')),
    event('radar:hidden', 4, radarHidden('p-bot')),
    event('radar:hunt', 5, radarHunt()),
  ]);

  RadarRound roundOf(BattleState state) => state.currentRound! as RadarRound;

  test(
    'round:start opens the hiding phase with your deal and nobody first',
    () {
      final state = started();
      final round = roundOf(state);

      expect(round.phase, RadarPhase.hiding);
      expect(round.cards, hasLength(3));
      expect(round.hidden, isNull);
      expect(round.hiddenBy, isEmpty);
      expect(round.scoutsLeft, 1);
      expect(state.firstMoverParticipantId, isNull);
      expect(state.phase, BattlePhase.inProgress);
    },
  );

  test('radar:hidden marks who hid, once each', () {
    final state = applyAll(started(), [
      event('radar:hidden', 3, radarHidden('p-bot')),
      event('radar:hidden', 4, radarHidden('p-bot')),
    ]);

    expect(roundOf(state).hiddenBy, {'p-bot'});
  });

  test('radar:hunt starts the hunt with its clock and the card you hid', () {
    final round = roundOf(hunting());

    expect(round.phase, RadarPhase.hunting);
    expect(round.huntDeadlineAt, DateTime.utc(2026, 11, 12, 10, 1, 25));
    expect(round.hidden?.entity.name, 'نوير');
    expect(round.hiddenBy, {'p-human', 'p-bot'});
  });

  test(
    'readings pile up per player, yours in full and the rival\'s as colours',
    () {
      final state = applyAll(hunting(), [
        event('radar:read', 6, radarReadOwn()),
        event('radar:read', 7, radarReadRival()),
        event('radar:read', 8, radarReadRival(guessNo: 2)),
      ]);
      final round = roundOf(state);

      expect(round.guessesOf('p-human').single.entity?.name, 'دروجبا');
      expect(round.guessesOf('p-bot'), hasLength(2));
      expect(round.guessesOf('p-bot').first.entity, isNull);
      expect(round.guessesLeftOf('p-human'), 7);
      expect(round.guessesLeftOf('p-bot'), 6);
    },
  );

  test('a reading replayed after a snapshot is not added twice', () {
    final once = applyAll(hunting(), [event('radar:read', 6, radarReadOwn())]);
    final again = applyBattleEvent(
      once,
      event('radar:read', 7, radarReadOwn()),
    );

    expect(roundOf(again).guessesOf('p-human'), hasLength(1));
  });

  test('round:result closes the round', () {
    final state = applyBattleEvent(
      hunting(),
      event('round:result', 6, {
        'roundNo': 1,
        'questionId': 'q-1',
        'winnerParticipantIds': ['p-human'],
        'reveal': <String, Object?>{},
        'points': [
          {'participantId': 'p-human', 'points': 1},
        ],
        'scores': [
          {'participantId': 'p-human', 'score': 1},
          {'participantId': 'p-bot', 'score': 0},
        ],
      }),
    );

    expect(state.currentRound, isNull);
    expect(state.scores['p-human'], 1);
  });
}
