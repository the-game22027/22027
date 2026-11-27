import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:the_game/core/models/public_user.dart';
import 'package:the_game/features/predictions/domain/models/prediction_codes.dart';
import 'package:the_game/features/predictions/domain/models/prediction_pick.dart';

part 'friend_prediction.freezed.dart';

/// A prediction of another player that the server chose to show (DEC-21: friends, after
/// kickoff). The app never decides visibility: what is missing was not sent.
@freezed
abstract class FriendPrediction with _$FriendPrediction {
  const FriendPrediction._();

  const factory FriendPrediction({
    required PublicUser user,
    required List<PredictionPick> picks,
    required PredictionStatus status,

    /// `null` until the match is scored.
    int? points,
  }) = _FriendPrediction;

  ExactScorePick? get exactScore =>
      picks.whereType<ExactScorePick>().firstOrNull;
}

/// One page of `GET /v1/matches/{matchId}/predictions/friends`.
@freezed
abstract class FriendPredictionPage with _$FriendPredictionPage {
  const FriendPredictionPage._();

  const factory FriendPredictionPage({
    required List<FriendPrediction> items,
    required String? nextCursor,
  }) = _FriendPredictionPage;

  bool get hasMorePages => nextCursor != null;
}
