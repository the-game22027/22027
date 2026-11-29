import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/battles/games/mines/domain/models/mines_round.dart';
import 'package:the_game/features/battles/games/mines/presentation/view_models/mines_detector_count.dart';

MinesRound _round(int roundNo, {int scans = 0, int? usesLeftFromServer}) =>
    MinesRound(
      roundNo: roundNo,
      criteria: const [],
      answerCount: 24,
      phase: MinesPhase.turns,
      yourScanCount: scans,
      detectorUsesLeft: usesLeftFromServer,
    );

void main() {
  group('your detector uses over a battle', () {
    test('a use in round 1 is still gone in round 2', () {
      final count = MinesDetectorCount()
        ..noteRound(_round(1), usesPerBattle: 1);
      expect(count.findUsesLeft(usesPerBattle: 1), 1);

      count.noteRound(_round(1, scans: 1), usesPerBattle: 1);
      expect(count.findUsesLeft(usesPerBattle: 1), 0);

      count.noteRound(_round(2), usesPerBattle: 1);
      expect(count.findUsesLeft(usesPerBattle: 1), 0);
    });

    test('two answers in one round both count', () {
      final count = MinesDetectorCount()
        ..noteRound(_round(1, scans: 1), usesPerBattle: 3)
        ..noteRound(_round(1, scans: 2), usesPerBattle: 3);
      expect(count.findUsesLeft(usesPerBattle: 3), 1);
    });

    test('a snapshot\'s count wins over the config', () {
      final count = MinesDetectorCount()
        ..noteRound(_round(2, usesLeftFromServer: 0), usesPerBattle: 1);
      expect(count.findUsesLeft(usesPerBattle: 1), 0);
    });

    test('a NO_DETECTOR_LEFT refusal means none left', () {
      final count = MinesDetectorCount()
        ..noteRound(_round(1), usesPerBattle: 2)
        ..noteNoDetectorLeft();
      expect(count.findUsesLeft(usesPerBattle: 2), 0);
    });

    test('nothing from the server: unknown, never a made-up number', () {
      final count = MinesDetectorCount()
        ..noteRound(_round(1, scans: 1), usesPerBattle: null);
      expect(count.findUsesLeft(usesPerBattle: null), isNull);
    });
  });
}
