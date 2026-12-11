import 'package:api_client/api_client.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:the_game/features/home/data/mappers/matches_hub_mappers.dart';

Map<String, Object?> _predictionJson({Map<String, Object?>? score}) => {
  'id': 'p-1',
  'matchId': 'm-1',
  'picks': [
    {'type': 'EXACT_SCORE', 'home': 2, 'away': 0},
  ],
  'revision': 1,
  'status': 'ACTIVE',
  'updatedAt': '2026-11-24T18:00:00Z',
  'locked': true,
  'isDouble': false,
  'score': ?score,
};

void main() {
  test('reads the score breakdown the server sent', () {
    final own = convertHubOwnPrediction(
      PredictionDto.fromJson(
        _predictionJson(
          score: {
            'points': 1,
            'scorePoints': 1,
            'motmPoints': null,
            'tier': 'WINNER_ONLY',
          },
        ),
      ),
    );

    expect(own?.points, 1);
    expect(own?.explanation, 'WINNER_ONLY');
  });

  test('leaves points and tier null while the match is not scored', () {
    final own = convertHubOwnPrediction(
      PredictionDto.fromJson(_predictionJson()),
    );

    expect(own?.points, isNull);
    expect(own?.explanation, isNull);
  });
}
