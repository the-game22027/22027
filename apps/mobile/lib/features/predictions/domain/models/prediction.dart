import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:the_game/features/predictions/domain/models/prediction_codes.dart';
import 'package:the_game/features/predictions/domain/models/prediction_pick.dart';

part 'prediction.freezed.dart';

/// The player's own prediction for a match (API §5, "Predictions").
@freezed
abstract class Prediction with _$Prediction {
  const Prediction._();

  const factory Prediction({
    required String id,
    required String matchId,
    required List<PredictionPick> picks,

    /// Grows with every change; another device's edit shows up as a higher revision.
    required int revision,
    required PredictionStatus status,
    required DateTime updatedAt,

    /// Kickoff reached (decided by the server): the prediction can no longer change.
    required bool isLocked,
  }) = _Prediction;

  ExactScorePick? get exactScore =>
      picks.whereType<ExactScorePick>().firstOrNull;
}
