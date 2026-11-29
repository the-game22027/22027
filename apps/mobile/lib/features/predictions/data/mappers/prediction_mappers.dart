/// Prediction DTOs of the generated client as domain models. Pure functions, no I/O.
library;

import 'package:api_client/api_client.dart';

import 'package:the_game/core/network/public_user_mapper.dart';
import 'package:the_game/core/time/parse_server_timestamp.dart';
import 'package:the_game/features/predictions/domain/models/friend_prediction.dart';
import 'package:the_game/features/predictions/domain/models/prediction.dart';
import 'package:the_game/features/predictions/domain/models/prediction_codes.dart';
import 'package:the_game/features/predictions/domain/models/prediction_pick.dart';
import 'package:the_game/features/predictions/domain/models/visible_prediction.dart';

SubmitPredictionDto convertExactScorePicksToSubmitRequest(
  List<ExactScorePick> picks,
) => SubmitPredictionDto(
  picks: [
    for (final pick in picks)
      SubmittedPickDto(type: 'EXACT_SCORE', home: pick.home, away: pick.away),
  ],
);

Prediction convertPrediction(PredictionDto prediction) => Prediction(
  id: prediction.id,
  matchId: prediction.matchId,
  picks: [for (final pick in prediction.picks) convertPredictionPick(pick)],
  revision: prediction.revision.toInt(),
  status: switch (prediction.status) {
    PredictionDtoStatusEnum.ACTIVE => PredictionStatus.active,
    PredictionDtoStatusEnum.VOID => PredictionStatus.voided,
    PredictionDtoStatusEnum.unknownDefaultOpenApi => PredictionStatus.unknown,
  },
  updatedAt: parseServerTimestamp(prediction.updatedAt),
  isLocked: prediction.locked,
);

FriendPredictionPage convertFriendPredictionPage(
  FriendPredictionPageDto page,
) => FriendPredictionPage(
  items: [
    for (final item in page.items)
      FriendPrediction(
        user: convertPublicUser(item.user),
        picks: [for (final pick in item.picks) convertPredictionPick(pick)],
        status: _convertVisibleStatus(item.status.value),
        points: item.score?.points.toInt(),
      ),
  ],
  nextCursor: page.nextCursor,
);

VisiblePredictionPage convertVisiblePredictionPage(
  VisiblePredictionPageDto page,
) => VisiblePredictionPage(
  items: [
    for (final item in page.items)
      VisiblePrediction(
        matchId: item.matchId,
        picks: [for (final pick in item.picks) convertPredictionPick(pick)],
        status: _convertVisibleStatus(item.status.value),
        updatedAt: parseServerTimestamp(item.updatedAt),
        points: item.score?.points.toInt(),
      ),
  ],
  nextCursor: page.nextCursor,
);

PredictionPick convertPredictionPick(PredictionPickDto pick) {
  final home = pick.home;
  final away = pick.away;
  return switch (pick.type) {
    PredictionPickDtoTypeEnum.EXACT_SCORE when home != null && away != null =>
      ExactScorePick(home: home.toInt(), away: away.toInt()),
    PredictionPickDtoTypeEnum.RESULT => ResultPick(switch (pick.outcome) {
      PredictionPickDtoOutcomeEnum.HOME => MatchOutcome.home,
      PredictionPickDtoOutcomeEnum.DRAW => MatchOutcome.draw,
      PredictionPickDtoOutcomeEnum.AWAY => MatchOutcome.away,
      PredictionPickDtoOutcomeEnum.unknownDefaultOpenApi ||
      null => MatchOutcome.unknown,
    }),
    _ => UnknownPick(pick.type.value),
  };
}

/// Both visible-prediction DTOs have their own status enum with the same wire values.
PredictionStatus _convertVisibleStatus(String status) => switch (status) {
  'ACTIVE' => PredictionStatus.active,
  'VOID' => PredictionStatus.voided,
  _ => PredictionStatus.unknown,
};
