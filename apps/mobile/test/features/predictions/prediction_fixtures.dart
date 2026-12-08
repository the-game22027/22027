/// Prediction payloads and domain fixtures shared by the predictions tests.
library;

import 'package:the_game/features/predictions/domain/models/prediction.dart';
import 'package:the_game/features/predictions/domain/models/prediction_codes.dart';
import 'package:the_game/features/predictions/domain/models/prediction_pick.dart';

Map<String, Object?> predictionJson({int home = 2, int away = 1}) => {
  'id': 'pr-1',
  'matchId': 'm-1',
  'picks': [
    {'type': 'EXACT_SCORE', 'home': home, 'away': away},
    {'type': 'RESULT', 'outcome': home > away ? 'HOME' : 'DRAW'},
    {'type': 'MOTM', 'playerId': 'p-1'},
  ],
  'revision': 3,
  'status': 'ACTIVE',
  'updatedAt': '2026-11-14T12:00:00Z',
  'locked': false,
  'isDouble': false,
};

const bobJson = {
  'id': 'u-2',
  'displayName': 'Bob',
  'username': null,
  'avatarUrl': null,
};

Prediction buildPrediction({
  String matchId = 'm-1',
  int home = 2,
  int away = 1,
  int revision = 1,
}) => Prediction(
  id: 'pr-1',
  matchId: matchId,
  picks: [ExactScorePick(home: home, away: away)],
  revision: revision,
  status: PredictionStatus.active,
  updatedAt: DateTime.utc(2026, 11, 14, 12),
  isLocked: false,
);
