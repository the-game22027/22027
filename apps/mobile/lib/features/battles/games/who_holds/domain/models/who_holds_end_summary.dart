import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:the_game/features/battles/games/who_holds/domain/models/who_holds_models.dart';

part 'who_holds_end_summary.freezed.dart';

@freezed
abstract class WhoHoldsRevealedCard with _$WhoHoldsRevealedCard {
  const factory WhoHoldsRevealedCard({
    required String participantId,
    required int cardNo,
    required String entityName,
    required WhoHoldsCondition shown,
    required WhoHoldsCondition hidden,
  }) = _WhoHoldsRevealedCard;
}

@freezed
abstract class WhoHoldsPlayerSummary with _$WhoHoldsPlayerSummary {
  const factory WhoHoldsPlayerSummary({
    required String participantId,
    required int stars,
    required int points,
    required int named,
    required int survived,
  }) = _WhoHoldsPlayerSummary;
}

@freezed
abstract class WhoHoldsFastestCatch with _$WhoHoldsFastestCatch {
  const factory WhoHoldsFastestCatch({
    required String guesserId,
    required String participantId,
    required String entityName,
    required int openTiles,
  }) = _WhoHoldsFastestCatch;
}

@freezed
abstract class WhoHoldsEndSummary with _$WhoHoldsEndSummary {
  const factory WhoHoldsEndSummary({
    required List<WhoHoldsRevealedCard> cards,
    required List<WhoHoldsPlayerSummary> players,
    WhoHoldsFastestCatch? fastestCatch,
    String? endReason,
  }) = _WhoHoldsEndSummary;
}

/// Latest live event banner on `MeenPlay` (`08` §24).
enum WhoHoldsNoticeKind { right, caught, survived, missed, star, left }

@freezed
abstract class WhoHoldsNotice with _$WhoHoldsNotice {
  const factory WhoHoldsNotice({
    required WhoHoldsNoticeKind kind,
    String? guesserId,
    String? participantId,
    String? entityName,
    int? cardNo,
    int? openTiles,
    int? points,
    int? stars,
  }) = _WhoHoldsNotice;
}

/// Remembered caught card for the brief caught look on the table (`MeenCard` `caught`).
@freezed
abstract class WhoHoldsCaughtCard with _$WhoHoldsCaughtCard {
  const factory WhoHoldsCaughtCard({
    required WhoHoldsCard card,
    required String guesserId,
    required String entityName,
    required int points,
  }) = _WhoHoldsCaughtCard;
}

/// Banner for `whoHolds:star`, shown until the player taps «كمّل».
@freezed
abstract class WhoHoldsStarMoment with _$WhoHoldsStarMoment {
  const factory WhoHoldsStarMoment({
    required String participantId,
    required int stars,
    String? lastEntityName,
    int? lastOpenTiles,
  }) = _WhoHoldsStarMoment;
}
