// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'prediction_week_day_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PredictionWeekDayDtoCWProxy {
  PredictionWeekDayDto date(String date);

  PredictionWeekDayDto matches(List<PredictionWeekMatchDto> matches);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `PredictionWeekDayDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// PredictionWeekDayDto(...).copyWith(id: 12, name: "My name")
  /// ````
  PredictionWeekDayDto call({
    String date,
    List<PredictionWeekMatchDto> matches,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfPredictionWeekDayDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfPredictionWeekDayDto.copyWith.fieldName(...)`
class _$PredictionWeekDayDtoCWProxyImpl
    implements _$PredictionWeekDayDtoCWProxy {
  const _$PredictionWeekDayDtoCWProxyImpl(this._value);

  final PredictionWeekDayDto _value;

  @override
  PredictionWeekDayDto date(String date) => this(date: date);

  @override
  PredictionWeekDayDto matches(List<PredictionWeekMatchDto> matches) =>
      this(matches: matches);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `PredictionWeekDayDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// PredictionWeekDayDto(...).copyWith(id: 12, name: "My name")
  /// ````
  PredictionWeekDayDto call({
    Object? date = const $CopyWithPlaceholder(),
    Object? matches = const $CopyWithPlaceholder(),
  }) {
    return PredictionWeekDayDto(
      date: date == const $CopyWithPlaceholder()
          ? _value.date
          // ignore: cast_nullable_to_non_nullable
          : date as String,
      matches: matches == const $CopyWithPlaceholder()
          ? _value.matches
          // ignore: cast_nullable_to_non_nullable
          : matches as List<PredictionWeekMatchDto>,
    );
  }
}

extension $PredictionWeekDayDtoCopyWith on PredictionWeekDayDto {
  /// Returns a callable class that can be used as follows: `instanceOfPredictionWeekDayDto.copyWith(...)` or like so:`instanceOfPredictionWeekDayDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PredictionWeekDayDtoCWProxy get copyWith =>
      _$PredictionWeekDayDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PredictionWeekDayDto _$PredictionWeekDayDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('PredictionWeekDayDto', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['date', 'matches']);
  final val = PredictionWeekDayDto(
    date: $checkedConvert('date', (v) => v as String),
    matches: $checkedConvert(
      'matches',
      (v) => (v as List<dynamic>)
          .map(
            (e) => PredictionWeekMatchDto.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$PredictionWeekDayDtoToJson(
  PredictionWeekDayDto instance,
) => <String, dynamic>{
  'date': instance.date,
  'matches': instance.matches.map((e) => e.toJson()).toList(),
};
