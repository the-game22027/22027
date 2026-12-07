import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/home/domain/models/hub_match_models.dart';
import 'package:the_game/features/home/presentation/view_models/prediction_phase.dart';

void main() {
  final now = DateTime.utc(2026, 12, 6, 18);
  HubMatch match(
    HubMatchStatus status, {
    bool predictable = true,
    int hours = 2,
  }) => HubMatch(
    id: 'm',
    competitionId: 'c',
    competitionName: 'League',
    homeTeam: const HubTeam(id: 'h', name: 'Home'),
    awayTeam: const HubTeam(id: 'a', name: 'Away'),
    kickoffAt: now.add(Duration(hours: hours)),
    status: status,
    isPredictable: predictable,
  );

  test('open only before kickoff and while the server says predictable', () {
    expect(
      findPredictionPhase(match(HubMatchStatus.scheduled), now),
      PredictionPhase.open,
    );
    expect(
      findPredictionPhase(
        match(HubMatchStatus.scheduled, predictable: false),
        now,
      ),
      PredictionPhase.locked,
    );
  });

  test(
    'a scheduled match past kickoff is locked, not "saved" (the stale status bug)',
    () {
      expect(
        findPredictionPhase(match(HubMatchStatus.scheduled, hours: -3), now),
        PredictionPhase.locked,
      );
    },
  );

  test('live, finished, postponed and called off follow the status', () {
    expect(
      findPredictionPhase(match(HubMatchStatus.live), now),
      PredictionPhase.live,
    );
    expect(
      findPredictionPhase(match(HubMatchStatus.finished), now),
      PredictionPhase.finished,
    );
    expect(
      findPredictionPhase(match(HubMatchStatus.postponed), now),
      PredictionPhase.postponed,
    );
    expect(
      findPredictionPhase(match(HubMatchStatus.cancelled), now),
      PredictionPhase.calledOff,
    );
    expect(
      findPredictionPhase(match(HubMatchStatus.abandoned), now),
      PredictionPhase.calledOff,
    );
  });
}
