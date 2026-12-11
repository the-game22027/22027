import 'package:flutter_test/flutter_test.dart';

import '../support/battle_fixtures.dart';
import '../support/battle_state_helpers.dart';

/// Between rounds every player says «نكمل» (`08` §2.5, ADR-0042).
void main() {
  final started = {
    'startedAt': '2026-11-12T10:00:03.000Z',
    'players': [humanPlayerJson, botPlayerJson],
  };
  final hold = {
    'nextRoundNo': 2,
    'deadlineAt': '2026-11-12T10:01:03.000Z',
    'readyParticipantIds': ['p-bot'],
  };

  test('battle:hold shows who is ready, and the next round:start ends it', () {
    final held = applyAll(foundBattle(), [
      event('battle:started', 2, started),
      event('battle:hold', 3, hold),
    ]);
    expect(held.hold?.nextRoundNo, 2);
    expect(held.hold?.readyParticipantIds, {'p-bot'});
    expect(held.hold?.deadlineAt, DateTime.utc(2026, 11, 12, 10, 1, 3));

    final next = applyAll(foundBattle(), [
      event('battle:started', 2, started),
      event('battle:hold', 3, hold),
      event('round:start', 4, {
        'roundNo': 2,
        'gameType': 'BUZZER',
        'answerKind': 'PLAYER',
        'stepCount': 3,
      }),
    ]);
    expect(next.hold, isNull);
  });
}
