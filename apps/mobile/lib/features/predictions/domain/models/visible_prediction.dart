import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:the_game/features/predictions/domain/models/prediction_codes.dart';
import 'package:the_game/features/predictions/domain/models/prediction_pick.dart';

part 'visible_prediction.freezed.dart';

/// One entry of another player's visible predictions (`GET /v1/users/{userId}/predictions`).
@freezed
abstract class VisiblePrediction with _$VisiblePrediction {
  const VisiblePrediction._();

  const factory VisiblePrediction({
    required String matchId,
    required List<PredictionPick> picks,
    required PredictionStatus status,
    required DateTime updatedAt,
    int? points,
  }) = _VisiblePrediction;

  ExactScorePick? get exactScore =>
      picks.whereType<ExactScorePick>().firstOrNull;
}

/// One page of `GET /v1/users/{userId}/predictions`.
@freezed
abstract class VisiblePredictionPage with _$VisiblePredictionPage {
  const VisiblePredictionPage._();

  const factory VisiblePredictionPage({
    required List<VisiblePrediction> items,
    required String? nextCursor,
  }) = _VisiblePredictionPage;

  bool get hasMorePages => nextCursor != null;
}
