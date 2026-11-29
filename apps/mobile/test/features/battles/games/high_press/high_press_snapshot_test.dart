import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/battles/engine/data/parsers/battle_snapshot_reader.dart';
import 'package:the_game/features/battles/games/high_press/domain/models/high_press_round.dart';
import 'package:the_game/features/battles/games/high_press/domain/models/press_card.dart';

import '../../support/battle_fixtures.dart';
import '../../support/battle_state_helpers.dart';
import 'high_press_payloads.dart';

void main() {
  Map<String, Object?> snapshotWith(Map<String, Object?> currentRound) => {
    'status': 'IN_PROGRESS',
    'gameType': 'HIGH_PRESS',
    'mode': 'MATCHMAKING',
    'players': [humanPlayerJson, botPlayerJson],
    'currentRound': currentRound,
    'rounds': <Object>[],
    'scores': <Object>[],
    'seq': 9,
  };

  test(
    'a snapshot restores the stack, my dealt cards and the turn deadline',
    () {
      final restored = applyBattleSnapshot(
        foundBattle(),
        snapshotWith({
          'roundNo': 1,
          'base': realMadridCard,
          'stack': [
            {'card': realMadridCard, 'addedBy': null},
            {'card': goalkeeperCard, 'addedBy': 'p-bot'},
          ],
          'depth': 2,
          'pots': [6, 10, 16, 24, 34],
          'pot': 10,
          'phase': 'TURN',
          'turnOf': 'p-human',
          'canStack': true,
          'canChallenge': true,
          'canClaim': false,
          'cards': [
            {
              'cardId': 'era:after-1990',
              'group': 'ERA',
              'label': 'مواليد بعد 1990',
            },
          ],
          'claimsLeft': {'p-human': 1, 'p-bot': 1},
          'burned': [
            {'entityId': 'e-bale', 'name': 'Gareth Bale'},
          ],
          'proof': null,
          'deadline': '2026-11-12T10:00:50.000Z',
          'points': <String, Object?>{},
        }),
      );
      final round = restored.currentRound! as HighPressRound;

      expect(round.depth, 2);
      expect(round.stack.last.addedBy, 'p-bot');
      expect(round.maxDepth, 5);
      expect(round.yourCards.single.group, PressCardGroup.era);
      expect(round.canChallenge, isTrue);
      expect(round.turnDeadlineAt, DateTime.utc(2026, 11, 12, 10, 0, 50));
      expect(round.proveDeadlineAt, isNull);
      expect(round.burned.single.name, 'Gareth Bale');
    },
  );

  test('a snapshot before the round starts has the base card only', () {
    final restored = applyBattleSnapshot(
      foundBattle(),
      snapshotWith({'roundNo': 1, 'base': realMadridCard}),
    );
    final round = restored.currentRound! as HighPressRound;

    expect(round.stack.single.card.cardId, 'club:Q8682');
    expect(round.maxDepth, isNull);
    expect(round.canStack, isFalse);
  });
}
