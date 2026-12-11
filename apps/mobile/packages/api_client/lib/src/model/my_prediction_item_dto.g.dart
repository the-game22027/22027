// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'my_prediction_item_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$MyPredictionItemDtoCWProxy {
  MyPredictionItemDto match(MatchSummaryDto match);

  MyPredictionItemDto prediction(PredictionDto prediction);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `MyPredictionItemDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// MyPredictionItemDto(...).copyWith(id: 12, name: "My name")
  /// ````
  MyPredictionItemDto call({MatchSummaryDto match, PredictionDto prediction});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfMyPredictionItemDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfMyPredictionItemDto.copyWith.fieldName(...)`
class _$MyPredictionItemDtoCWProxyImpl implements _$MyPredictionItemDtoCWProxy {
  const _$MyPredictionItemDtoCWProxyImpl(this._value);

  final MyPredictionItemDto _value;

  @override
  MyPredictionItemDto match(MatchSummaryDto match) => this(match: match);

  @override
  MyPredictionItemDto prediction(PredictionDto prediction) =>
      this(prediction: prediction);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `MyPredictionItemDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// MyPredictionItemDto(...).copyWith(id: 12, name: "My name")
  /// ````
  MyPredictionItemDto call({
    Object? match = const $CopyWithPlaceholder(),
    Object? prediction = const $CopyWithPlaceholder(),
  }) {
    return MyPredictionItemDto(
      match: match == const $CopyWithPlaceholder()
          ? _value.match
          // ignore: cast_nullable_to_non_nullable
          : match as MatchSummaryDto,
      prediction: prediction == const $CopyWithPlaceholder()
          ? _value.prediction
          // ignore: cast_nullable_to_non_nullable
          : prediction as PredictionDto,
    );
  }
}

extension $MyPredictionItemDtoCopyWith on MyPredictionItemDto {
  /// Returns a callable class that can be used as follows: `instanceOfMyPredictionItemDto.copyWith(...)` or like so:`instanceOfMyPredictionItemDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$MyPredictionItemDtoCWProxy get copyWith =>
      _$MyPredictionItemDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MyPredictionItemDto _$MyPredictionItemDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('MyPredictionItemDto', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['match', 'prediction']);
      final val = MyPredictionItemDto(
        match: $checkedConvert(
          'match',
          (v) => MatchSummaryDto.fromJson(v as Map<String, dynamic>),
        ),
        prediction: $checkedConvert(
          'prediction',
          (v) => PredictionDto.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    });

Map<String, dynamic> _$MyPredictionItemDtoToJson(
  MyPredictionItemDto instance,
) => <String, dynamic>{
  'match': instance.match.toJson(),
  'prediction': instance.prediction.toJson(),
};
