import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:the_game/features/predictions/domain/models/prediction_codes.dart';

part 'prediction_pick.freezed.dart';

@freezed
sealed class PredictionPick with _$PredictionPick {
  /// The score the player predicts. The only pick the player submits today.
  const factory PredictionPick.exactScore({
    required int home,
    required int away,
  }) = ExactScorePick;

  /// Derived by the server from the exact score (DEC-03); never sent by the app.
  const factory PredictionPick.result(MatchOutcome outcome) = ResultPick;

  /// A pick type this app version does not know yet.
  const factory PredictionPick.unknown(String type) = UnknownPick;
}
