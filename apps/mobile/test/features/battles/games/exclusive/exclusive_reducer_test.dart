import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/games/exclusive/domain/models/exclusive_parts.dart';
import 'package:the_game/features/battles/games/exclusive/domain/models/exclusive_round.dart';

import '../../support/battle_state_helpers.dart';
import 'exclusive_fixtures.dart';

void main() {
  BattleState picking() =>
      applyAll(foundBattle(), [event('round:start', 2, exclusiveRoundStart())]);
  BattleState writing() =>
      applyAll(picking(), [event('exclusive:picked', 3, exclusivePicked())]);
  ExclusiveRound roundOf(BattleState state) =>
      state.currentRound! as ExclusiveRound;

  group('an exclusive round', () {
    test('starts in picking with the three lists and nothing written', () {
      final round = roundOf(picking());
      expect(round.phase, ExclusivePhase.picking);
      expect(round.captainId, 'p-bot');
      expect(round.lists, hasLength(3));
      expect(round.picked, isNull);
      expect(round.entries, isEmpty);
    });

    test('the picked list opens writing and keeps the auto flag', () {
      final round = roundOf(
        applyAll(picking(), [
          event('exclusive:picked', 3, exclusivePicked(auto: true)),
        ]),
      );
      expect(round.phase, ExclusivePhase.writing);
      expect(round.picked?.title, 'الفايزين بالكرة الذهبية');
      expect(round.picked?.isAutoPicked, isTrue);
    });

    test('progress shows only counts and replaces the earlier count', () {
      final state = applyAll(writing(), [
        event('exclusive:progress', 4, {
          'roundNo': 2,
          'participantId': 'p-bot',
          'filled': 1,
          'locked': false,
        }),
        event('exclusive:progress', 5, {
          'roundNo': 2,
          'participantId': 'p-bot',
          'filled': 3,
          'locked': true,
        }),
      ]);
      final round = roundOf(state);
      expect(round.progressOf('p-bot').filled, 3);
      expect(round.progressOf('p-bot').isLocked, isTrue);
      expect(round.progressOf('p-human').filled, 0);
      expect(round.entries, isEmpty);
    });

    test('an event of another round changes nothing', () {
      final state = applyAll(writing(), [
        event('exclusive:progress', 4, {
          'roundNo': 1,
          'participantId': 'p-bot',
          'filled': 3,
          'locked': true,
        }),
        event('exclusive:picked', 5, exclusivePicked(roundNo: 1, auto: true)),
      ]);
      final round = roundOf(state);
      expect(round.progressOf('p-bot').isLocked, isFalse);
      expect(round.picked?.isAutoPicked, isFalse);
    });

    test(
      'round:result ends the round and keeps the whole reveal for the screen',
      () {
        final state = applyAll(writing(), [
          event('round:result', 4, exclusiveRoundResult()),
        ]);
        expect(state.currentRound, isNull);
        expect(state.scores['p-human'], 5);
        expect(state.finishedRounds.last.reveal['rows'], hasLength(5));
      },
    );

    test('a new round starts clean after a reveal', () {
      final state = applyAll(writing(), [
        event('round:result', 4, exclusiveRoundResult()),
        event('round:start', 5, exclusiveRoundStart(roundNo: 3)),
      ]);
      final round = roundOf(state);
      expect(round.roundNo, 3);
      expect(round.phase, ExclusivePhase.picking);
      expect(round.progressByParticipant, isEmpty);
    });
  });

  test('readsUsed counts only reads', () {
    final round = roundOf(picking()).copyWith(
      entries: const [
        ExclusiveEntry(slot: 0, kind: ExclusiveEntryKind.name, text: 'a'),
        ExclusiveEntry(
          slot: 2,
          kind: ExclusiveEntryKind.read,
          text: 'b',
          targetId: 'p-bot',
        ),
      ],
    );
    expect(round.readsUsed, 1);
  });
}
