// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'prediction_score_breakdown_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PredictionScoreBreakdownDtoCWProxy {
  PredictionScoreBreakdownDto motmPoints(num? motmPoints);

  PredictionScoreBreakdownDto points(num points);

  PredictionScoreBreakdownDto scorePoints(num scorePoints);

  PredictionScoreBreakdownDto tier(PredictionScoreBreakdownDtoTierEnum tier);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `PredictionScoreBreakdownDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// PredictionScoreBreakdownDto(...).copyWith(id: 12, name: "My name")
  /// ````
  PredictionScoreBreakdownDto call({
    num? motmPoints,
    num points,
    num scorePoints,
    PredictionScoreBreakdownDtoTierEnum tier,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfPredictionScoreBreakdownDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfPredictionScoreBreakdownDto.copyWith.fieldName(...)`
class _$PredictionScoreBreakdownDtoCWProxyImpl
    implements _$PredictionScoreBreakdownDtoCWProxy {
  const _$PredictionScoreBreakdownDtoCWProxyImpl(this._value);

  final PredictionScoreBreakdownDto _value;

  @override
  PredictionScoreBreakdownDto motmPoints(num? motmPoints) =>
      this(motmPoints: motmPoints);

  @override
  PredictionScoreBreakdownDto points(num points) => this(points: points);

  @override
  PredictionScoreBreakdownDto scorePoints(num scorePoints) =>
      this(scorePoints: scorePoints);

  @override
  PredictionScoreBreakdownDto tier(PredictionScoreBreakdownDtoTierEnum tier) =>
      this(tier: tier);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `PredictionScoreBreakdownDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// PredictionScoreBreakdownDto(...).copyWith(id: 12, name: "My name")
  /// ````
  PredictionScoreBreakdownDto call({
    Object? motmPoints = const $CopyWithPlaceholder(),
    Object? points = const $CopyWithPlaceholder(),
    Object? scorePoints = const $CopyWithPlaceholder(),
    Object? tier = const $CopyWithPlaceholder(),
  }) {
    return PredictionScoreBreakdownDto(
      motmPoints: motmPoints == const $CopyWithPlaceholder()
          ? _value.motmPoints
          // ignore: cast_nullable_to_non_nullable
          : motmPoints as num?,
      points: points == const $CopyWithPlaceholder()
          ? _value.points
          // ignore: cast_nullable_to_non_nullable
          : points as num,
      scorePoints: scorePoints == const $CopyWithPlaceholder()
          ? _value.scorePoints
          // ignore: cast_nullable_to_non_nullable
          : scorePoints as num,
      tier: tier == const $CopyWithPlaceholder()
          ? _value.tier
          // ignore: cast_nullable_to_non_nullable
          : tier as PredictionScoreBreakdownDtoTierEnum,
    );
  }
}

extension $PredictionScoreBreakdownDtoCopyWith on PredictionScoreBreakdownDto {
  /// Returns a callable class that can be used as follows: `instanceOfPredictionScoreBreakdownDto.copyWith(...)` or like so:`instanceOfPredictionScoreBreakdownDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PredictionScoreBreakdownDtoCWProxy get copyWith =>
      _$PredictionScoreBreakdownDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PredictionScoreBreakdownDto _$PredictionScoreBreakdownDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('PredictionScoreBreakdownDto', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const ['motmPoints', 'points', 'scorePoints', 'tier'],
  );
  final val = PredictionScoreBreakdownDto(
    motmPoints: $checkedConvert('motmPoints', (v) => v as num?),
    points: $checkedConvert('points', (v) => v as num),
    scorePoints: $checkedConvert('scorePoints', (v) => v as num),
    tier: $checkedConvert(
      'tier',
      (v) => $enumDecode(
        _$PredictionScoreBreakdownDtoTierEnumEnumMap,
        v,
        unknownValue: PredictionScoreBreakdownDtoTierEnum.unknownDefaultOpenApi,
      ),
    ),
  );
  return val;
});

Map<String, dynamic> _$PredictionScoreBreakdownDtoToJson(
  PredictionScoreBreakdownDto instance,
) => <String, dynamic>{
  'motmPoints': instance.motmPoints,
  'points': instance.points,
  'scorePoints': instance.scorePoints,
  'tier': _$PredictionScoreBreakdownDtoTierEnumEnumMap[instance.tier]!,
};

const _$PredictionScoreBreakdownDtoTierEnumEnumMap = {
  PredictionScoreBreakdownDtoTierEnum.WRONG: 'WRONG',
  PredictionScoreBreakdownDtoTierEnum.EXACT_SCORE: 'EXACT_SCORE',
  PredictionScoreBreakdownDtoTierEnum.WINNER_AND_GOAL_DIFFERENCE:
      'WINNER_AND_GOAL_DIFFERENCE',
  PredictionScoreBreakdownDtoTierEnum.WINNER_ONLY: 'WINNER_ONLY',
  PredictionScoreBreakdownDtoTierEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
