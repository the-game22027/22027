import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/battles/engine/data/parsers/battle_snapshot_reader.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/games/exclusive/domain/models/exclusive_reveal.dart';
import 'package:the_game/features/battles/games/exclusive/domain/models/exclusive_round.dart';

import '../../support/battle_state_helpers.dart';
import 'exclusive_fixtures.dart';

void main() {
  ExclusiveRound roundOf(BattleState state) =>
      state.currentRound! as ExclusiveRound;

  group('a snapshot (resync)', () {
    BattleState restore(Map<String, Object?> round) =>
        applyBattleSnapshot(foundBattle(), exclusiveSnapshot(round));
    const base = {
      'roundNo': 2,
      'captainId': 'p-bot',
      'order': ['p-human', 'p-bot', 'p-third'],
    };

    test('in picking restores the lists and the pick deadline', () {
      final round = roundOf(
        restore({
          ...base,
          'phase': 'PICKING',
          'lists': exclusiveLists,
          'pickDeadlineAt': '2026-11-12T10:00:10.000Z',
        }),
      );
      expect(round.phase, ExclusivePhase.picking);
      expect(round.lists, hasLength(3));
      expect(round.pickDeadlineAt, DateTime.utc(2026, 11, 12, 10, 0, 10));
    });

    test(
      'in writing restores the list, everyone\'s progress and only my entries',
      () {
        final round = roundOf(
          restore({
            ...base,
            'phase': 'WRITING',
            ...exclusivePicked()..remove('roundNo'),
            'progress': [
              {'participantId': 'p-bot', 'filled': 2, 'locked': false},
              {'participantId': 'p-human', 'filled': 1, 'locked': false},
            ],
            'entries': [
              {'slot': 0, 'kind': 'NAME', 'text': 'ميسي'},
            ],
          }),
        );
        expect(round.phase, ExclusivePhase.writing);
        expect(round.picked?.slots, 3);
        expect(round.progressOf('p-bot').filled, 2);
        expect(round.entries.single.text, 'ميسي');
        expect(round.entryInSlot(1), isNull);
      },
    );

    test('a locked player stays locked after a resync', () {
      final round = roundOf(
        restore({
          ...base,
          'phase': 'WRITING',
          ...exclusivePicked()..remove('roundNo'),
          'progress': [
            {'participantId': 'p-human', 'filled': 3, 'locked': true},
          ],
        }),
      );
      expect(round.progressOf('p-human').isLocked, isTrue);
    });

    test('a reveal that came while the app was away is in the snapshot', () {
      final round = roundOf(
        restore({
          ...base,
          'phase': 'REVEALING',
          ...exclusivePicked()..remove('roundNo'),
          'reveal': exclusiveRevealJson,
        }),
      );
      expect(round.phase, ExclusivePhase.revealing);
      final reveal = round.reveal!;
      expect(reveal.rows, hasLength(5));
      expect(reveal.rows.first.kind, ExclusiveRowKind.clash);
      expect(reveal.nextRoundAt, DateTime.utc(2026, 11, 12, 10, 0, 50));
    });

    test('a snapshot replaces what the app had, then events go on', () {
      final restored = restore({
        ...base,
        'phase': 'WRITING',
        ...exclusivePicked()..remove('roundNo'),
      });
      final next = applyAll(restored, [
        event('exclusive:progress', 10, {
          'roundNo': 2,
          'participantId': 'p-third',
          'filled': 3,
          'locked': true,
        }),
      ]);
      expect(roundOf(next).progressOf('p-third').isLocked, isTrue);
    });
  });
}
