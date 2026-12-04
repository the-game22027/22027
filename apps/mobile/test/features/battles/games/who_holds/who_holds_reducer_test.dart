import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/games/who_holds/domain/models/who_holds_end_reader.dart';
import 'package:the_game/features/battles/games/who_holds/domain/models/who_holds_end_summary.dart';
import 'package:the_game/features/battles/games/who_holds/domain/models/who_holds_models.dart';
import 'package:the_game/features/battles/games/who_holds/domain/models/who_holds_round.dart';

import '../../support/battle_state_helpers.dart';
import 'who_holds_fixtures.dart';

void main() {
  BattleState picking() => applyAll(foundBattle(), [
    event('round:start', 2, whoHoldsRoundStart()),
    event('whoHolds:conditions', 3, whoHoldsConditions()),
  ]);

  BattleState playing() => applyAll(picking(), [
    event('whoHolds:card', 4, whoHoldsOwnerCard()),
    event('whoHolds:card', 5, whoHoldsPublicCard()),
    event('whoHolds:started', 6, {
      'roundNo': 1,
      'nextFlipAt': '2026-12-04T12:01:05.000Z',
    }),
  ]);

  WhoHoldsRound roundOf(BattleState state) =>
      state.currentRound! as WhoHoldsRound;

  test('round:start and whoHolds:conditions initialize picking state', () {
    final round = roundOf(picking());
    expect(round.phase, WhoHoldsPhase.picking);
    expect(round.isHost('p-human'), isTrue);
    expect(round.seatOrder, ['p-human', 'p-bot', 'p-third']);
    expect(round.pendingConditions?.conditions, hasLength(2));
    expect(round.pendingConditions?.broader, 0);
    expect(round.pendingConditions?.isRepick, isFalse);
  });

  test('whoHolds:seat updates only that seat state', () {
    final state = applyAll(picking(), [
      event('whoHolds:seat', 4, {
        'roundNo': 1,
        'participantId': 'p-bot',
        'state': 'CHOOSING',
      }),
    ]);
    final round = roundOf(state);
    expect(round.seatOf('p-bot').state, WhoHoldsSeatState.choosing);
    expect(round.seatOf('p-human').state, WhoHoldsSeatState.picking);
  });

  test(
    'whoHolds:card sets private myCard for owner and public card for rival',
    () {
      final round = roundOf(playing());
      expect(round.phase, WhoHoldsPhase.playing);
      expect(round.myCard?.entityName, 'زيدان');
      expect(round.myCard?.shown?.label, 'لعب في يوفنتوس');
      expect(round.pendingConditions, isNull);
      expect(round.cardOf('p-bot')?.entityName, isNull);
      expect(round.cardOf('p-bot')?.tiles, hasLength(7));
      expect(round.seatOf('p-bot').state, WhoHoldsSeatState.onTable);
    },
  );

  test('whoHolds:flip opens exact tile and updates nextFlipAt', () {
    final state = applyAll(playing(), [
      event('whoHolds:flip', 7, {
        'roundNo': 1,
        'participantId': 'p-bot',
        'cardNo': 2,
        'tile': 2,
        'axis': 'BORN',
        'value': {'number': 1978},
        'nextFlipAt': '2026-12-04T12:01:10.000Z',
      }),
    ]);
    final round = roundOf(state);
    expect(round.cardOf('p-bot')?.tiles[2].isOpen, isTrue);
    expect(round.cardOf('p-bot')?.tiles[2].value?.displayText, '1978');
    expect(round.nextFlipAt, DateTime.utc(2026, 12, 4, 12, 1, 10));
  });

  test('whoHolds:named removes caught card, updates counts and notice', () {
    final state = applyAll(playing(), [
      event('whoHolds:named', 7, {
        'roundNo': 1,
        'guesserId': 'p-human',
        'participantId': 'p-bot',
        'cardNo': 2,
        'entity': {'id': 'ent-drogba', 'name': 'دروجبا'},
        'openTiles': 2,
        'points': {'p-human': 3},
        'counts': {'p-human': 3, 'p-bot': 0, 'p-third': 0},
      }),
    ]);
    final round = roundOf(state);
    expect(round.cardOf('p-bot'), isNull);
    expect(round.recentCaught['p-bot']?.entityName, 'دروجبا');
    expect(round.seatOf('p-human').count, 3);
    expect(round.lastNotice?.kind, WhoHoldsNoticeKind.right);
  });

  test('whoHolds:missed records notice without mutating cards', () {
    final state = applyAll(playing(), [
      event('whoHolds:missed', 7, {
        'roundNo': 1,
        'guesserId': 'p-human',
        'participantId': 'p-bot',
        'cardNo': 2,
      }),
    ]);
    final round = roundOf(state);
    expect(round.lastNotice?.kind, WhoHoldsNoticeKind.missed);
    expect(round.cardOf('p-bot'), isNotNull);
  });

  test('whoHolds:survived clears owner myCard and updates count', () {
    final state = applyAll(playing(), [
      event('whoHolds:survived', 7, {
        'roundNo': 1,
        'participantId': 'p-human',
        'cardNo': 1,
        'entity': {'id': 'ent-zidane', 'name': 'زيدان'},
        'points': {'p-human': 2},
        'counts': {'p-human': 2, 'p-bot': 0, 'p-third': 0},
      }),
    ]);
    final round = roundOf(state);
    expect(round.myCard, isNull);
    expect(round.seatOf('p-human').count, 2);
    expect(round.lastNotice?.kind, WhoHoldsNoticeKind.survived);
  });

  test(
    'whoHolds:star increments stars, resets counts, and sets starMoment',
    () {
      final state = applyAll(playing(), [
        event('whoHolds:star', 7, {
          'roundNo': 1,
          'participantId': 'p-human',
          'stars': {'p-human': 1, 'p-bot': 0, 'p-third': 0},
          'counts': {'p-human': 0, 'p-bot': 0, 'p-third': 0},
        }),
      ]);
      final round = roundOf(state);
      expect(round.seatOf('p-human').stars, 1);
      expect(round.seatOf('p-human').count, 0);
      expect(round.starMoment?.participantId, 'p-human');
      expect(round.starMoment?.stars, 1);
    },
  );

  test('whoHolds:left marks seat left and removes card', () {
    final state = applyAll(playing(), [
      event('whoHolds:left', 7, {
        'roundNo': 1,
        'participantId': 'p-bot',
        'cardNo': 2,
        'entity': {'id': 'ent-drogba', 'name': 'دروجبا'},
      }),
    ]);
    final round = roundOf(state);
    expect(round.seatOf('p-bot').state, WhoHoldsSeatState.left);
    expect(round.cardOf('p-bot'), isNull);
    expect(round.lastNotice?.kind, WhoHoldsNoticeKind.left);
  });

  test('round:result finishes round and reveal parses into end summary', () {
    final state = applyAll(playing(), [
      event('round:result', 7, whoHoldsRoundResult()),
    ]);
    expect(state.currentRound, isNull);
    expect(state.scores['p-human'], 2);
    final summary = readWhoHoldsEndSummary(state.finishedRounds.last.reveal);
    expect(summary.players, hasLength(3));
    expect(summary.fastestCatch?.entityName, 'زيدان');
    expect(summary.fastestCatch?.openTiles, 1);
  });
}
