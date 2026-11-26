import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/battles/engine/data/parsers/battle_snapshot_reader.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/games/vault/domain/models/vault_round.dart';

import '../../support/battle_fixtures.dart';
import '../../support/battle_state_helpers.dart';

void main() {
  group('a vault round', () {
    BattleState playVaultRound() => applyAll(foundBattle(), [
      event('round:start', 2, {
        'roundNo': 1,
        'gameType': 'VAULT',
        'questions': ['سؤال ١؟', 'سؤال ٢؟', 'سؤال ٣؟', 'سؤال ٤؟'],
        'slotCount': 4,
        'roundDeadlineAt': '2026-11-12T10:02:00.000Z',
        'firstLeakAt': '2026-11-12T10:00:45.000Z',
      }),
      event('vault:tried', 3, {
        'roundNo': 1,
        'participantId': 'p-bot',
        'tries': 1,
      }),
      event('vault:leak', 4, {
        'roundNo': 1,
        'position': 2,
        'answer': 23,
        'nextLeakAt': '2026-11-12T10:01:00.000Z',
      }),
    ]);

    test('the questions, the opponent try count and a leaked answer', () {
      final round = playVaultRound().currentRound! as VaultRound;
      expect(round.questions, hasLength(4));
      expect(round.slotCount, 4);
      expect(round.triesByParticipant, {'p-bot': 1});
      expect(round.leakedAnswers.single.position, 2);
      expect(round.leakedAnswers.single.answer, 23);
      expect(round.nextLeakAt, DateTime.utc(2026, 11, 12, 10, 1));
    });

    test('the last leak clears the next leak time', () {
      final state = applyAll(playVaultRound(), [
        event('vault:leak', 5, {
          'roundNo': 1,
          'position': 0,
          'answer': 11,
          'nextLeakAt': null,
        }),
      ]);
      final round = state.currentRound! as VaultRound;
      expect(round.leakedAnswers.map((leak) => leak.answer), [23, 11]);
      expect(round.nextLeakAt, isNull);
    });

    test('a snapshot restores leaks, tries and your own lockout', () {
      final restored = applyBattleSnapshot(playVaultRound(), {
        'status': 'IN_PROGRESS',
        'gameType': 'VAULT',
        'mode': 'MATCHMAKING',
        'players': [humanPlayerJson, botPlayerJson],
        'currentRound': {
          'roundNo': 1,
          'questions': ['سؤال ١؟', 'سؤال ٢؟', 'سؤال ٣؟', 'سؤال ٤؟'],
          'slotCount': 4,
          'leaked': [
            {'position': 2, 'answer': 23},
          ],
          'tries': {'p-human': 2, 'p-bot': 1},
          'lockedUntil': '2026-11-12T10:00:50.000Z',
          'roundDeadlineAt': '2026-11-12T10:02:00.000Z',
          'nextLeakAt': '2026-11-12T10:01:00.000Z',
        },
        'rounds': <Object>[],
        'scores': <Object>[],
        'seq': 6,
      });
      final round = restored.currentRound! as VaultRound;
      expect(round.triesByParticipant, {'p-human': 2, 'p-bot': 1});
      expect(round.yourLockedUntil, DateTime.utc(2026, 11, 12, 10, 0, 50));
      expect(round.leakedAnswers.single.answer, 23);
    });
  });
}
