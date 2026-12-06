// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'prediction_week_match_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PredictionWeekMatchDtoCWProxy {
  PredictionWeekMatchDto match(MatchSummaryDto match);

  PredictionWeekMatchDto prediction(PredictionDto? prediction);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `PredictionWeekMatchDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// PredictionWeekMatchDto(...).copyWith(id: 12, name: "My name")
  /// ````
  PredictionWeekMatchDto call({
    MatchSummaryDto match,
    PredictionDto? prediction,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfPredictionWeekMatchDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfPredictionWeekMatchDto.copyWith.fieldName(...)`
class _$PredictionWeekMatchDtoCWProxyImpl
    implements _$PredictionWeekMatchDtoCWProxy {
  const _$PredictionWeekMatchDtoCWProxyImpl(this._value);

  final PredictionWeekMatchDto _value;

  @override
  PredictionWeekMatchDto match(MatchSummaryDto match) => this(match: match);

  @override
  PredictionWeekMatchDto prediction(PredictionDto? prediction) =>
      this(prediction: prediction);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `PredictionWeekMatchDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// PredictionWeekMatchDto(...).copyWith(id: 12, name: "My name")
  /// ````
  PredictionWeekMatchDto call({
    Object? match = const $CopyWithPlaceholder(),
    Object? prediction = const $CopyWithPlaceholder(),
  }) {
    return PredictionWeekMatchDto(
      match: match == const $CopyWithPlaceholder()
          ? _value.match
          // ignore: cast_nullable_to_non_nullable
          : match as MatchSummaryDto,
      prediction: prediction == const $CopyWithPlaceholder()
          ? _value.prediction
          // ignore: cast_nullable_to_non_nullable
          : prediction as PredictionDto?,
    );
  }
}

extension $PredictionWeekMatchDtoCopyWith on PredictionWeekMatchDto {
  /// Returns a callable class that can be used as follows: `instanceOfPredictionWeekMatchDto.copyWith(...)` or like so:`instanceOfPredictionWeekMatchDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PredictionWeekMatchDtoCWProxy get copyWith =>
      _$PredictionWeekMatchDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PredictionWeekMatchDto _$PredictionWeekMatchDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('PredictionWeekMatchDto', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['match', 'prediction']);
  final val = PredictionWeekMatchDto(
    match: $checkedConvert(
      'match',
      (v) => MatchSummaryDto.fromJson(v as Map<String, dynamic>),
    ),
    prediction: $checkedConvert(
      'prediction',
      (v) =>
          v == null ? null : PredictionDto.fromJson(v as Map<String, dynamic>),
    ),
  );
  return val;
});

Map<String, dynamic> _$PredictionWeekMatchDtoToJson(
  PredictionWeekMatchDto instance,
) => <String, dynamic>{
  'match': instance.match.toJson(),
  'prediction': instance.prediction?.toJson(),
};
