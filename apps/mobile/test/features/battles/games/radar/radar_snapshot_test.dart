import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/battles/engine/data/parsers/battle_snapshot_reader.dart';
import 'package:the_game/features/battles/games/radar/domain/models/radar_axis.dart';
import 'package:the_game/features/battles/games/radar/domain/models/radar_round.dart';
import 'package:the_game/features/battles/games/radar/domain/models/radar_tile.dart';

import '../../support/battle_fixtures.dart';
import '../../support/battle_state_helpers.dart';
import 'radar_payloads.dart';

void main() {
  RadarRound restore(Map<String, Object?> round) =>
      applyBattleSnapshot(foundBattle(), {
            'status': 'IN_PROGRESS',
            'gameType': 'RADAR',
            'mode': 'MATCHMAKING',
            'players': [humanPlayerJson, botPlayerJson],
            'currentRound': round,
            'rounds': <Object>[],
            'scores': <Object>[],
            'seq': 9,
          }).currentRound!
          as RadarRound;

  test('a resync while hiding restores the deal and the deadline', () {
    final round = restore(
      radarSnapshotRound(phase: 'HIDING', hasHidden: false),
    );

    expect(round.phase, RadarPhase.hiding);
    expect(round.cards.map((card) => card.entity.name), [
      'كافو',
      'نوير',
      'ميسي',
    ]);
    expect(round.hidden, isNull);
    expect(round.hiddenBy, isEmpty);
    expect(round.hideDeadlineAt, DateTime.utc(2026, 11, 12, 10, 0, 10));
    expect(round.huntDeadlineAt, isNull);
    expect(round.guessesByParticipant, isEmpty);
  });

  test('a resync after hiding restores the card you hid and who hid', () {
    final round = restore(radarSnapshotRound(phase: 'HIDING'));

    expect(round.hidden?.entity.name, 'نوير');
    expect(round.hiddenBy, {'p-human'});
  });

  test(
    'a resync mid-hunt restores your readings in full and the rival\'s as colours',
    () {
      final round = restore(radarSnapshotRound());

      expect(round.phase, RadarPhase.hunting);
      expect(round.huntDeadlineAt, DateTime.utc(2026, 11, 12, 10, 1, 25));
      expect(round.hidden?.entity.name, 'نوير');
      expect(round.guessesOf('p-human').single.entity?.name, 'دروجبا');
      expect(round.guessesOf('p-human').single.tiles[2].arrow, RadarArrow.up);
      expect(round.guessesOf('p-bot'), hasLength(2));
      expect(round.guessesOf('p-bot').first.entity, isNull);
      expect(round.guessesLeftOf('p-human'), 7);
      expect(round.scoutsLeft, 1);
      expect(round.scout, isNull);
    },
  );

  test('a resync restores a scout you already used', () {
    final round = restore(radarSnapshotRound(hasScout: true));

    expect(round.scoutsLeft, 0);
    expect(round.scout?.axis, RadarAxis.nation);
    expect(round.scout?.value.text, 'السنغال');
  });
}
