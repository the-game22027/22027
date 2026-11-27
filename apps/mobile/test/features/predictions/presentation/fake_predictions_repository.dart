import 'package:the_game/features/predictions/domain/models/friend_prediction.dart';
import 'package:the_game/features/predictions/domain/models/prediction.dart';
import 'package:the_game/features/predictions/domain/models/prediction_pick.dart';
import 'package:the_game/features/predictions/domain/models/visible_prediction.dart';
import 'package:the_game/features/predictions/domain/repositories/predictions_repository.dart';

import '../prediction_fixtures.dart';

class FakePredictionsRepository implements PredictionsRepository {
  FakePredictionsRepository({this.initialPrediction});

  Prediction? initialPrediction;
  Object? submitFailure;
  final List<({String matchId, List<ExactScorePick> picks})> submissions = [];

  @override
  Future<Prediction?> fetchOwnPrediction(String matchId) async {
    await Future<void>.delayed(Duration.zero);
    return initialPrediction;
  }

  @override
  Future<Prediction> submitPrediction({
    required String matchId,
    required List<ExactScorePick> picks,
  }) async {
    submissions.add((matchId: matchId, picks: picks));
    await Future<void>.delayed(Duration.zero);
    if (submitFailure case final error?) throw error;
    final pick = picks.single;
    return buildPrediction(
      matchId: matchId,
      home: pick.home,
      away: pick.away,
      revision: (initialPrediction?.revision ?? 0) + 1,
    );
  }

  @override
  Future<FriendPredictionPage> fetchFriendsPredictions(
    String matchId, {
    int? limit,
    String? cursor,
  }) => throw UnimplementedError();

  @override
  Future<VisiblePredictionPage> fetchPredictionsOfUser(
    String userId, {
    int? limit,
    String? cursor,
  }) => throw UnimplementedError();
}
