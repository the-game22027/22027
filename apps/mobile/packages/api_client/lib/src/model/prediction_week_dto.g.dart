// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'prediction_week_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PredictionWeekDtoCWProxy {
  PredictionWeekDto days(List<PredictionWeekDayDto> days);

  PredictionWeekDto doubleMatchId(String? doubleMatchId);

  PredictionWeekDto lastDay(String lastDay);

  PredictionWeekDto serverTime(String serverTime);

  PredictionWeekDto timezone(String timezone);

  PredictionWeekDto today(String today);

  PredictionWeekDto weekStartsOn(String weekStartsOn);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `PredictionWeekDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// PredictionWeekDto(...).copyWith(id: 12, name: "My name")
  /// ````
  PredictionWeekDto call({
    List<PredictionWeekDayDto> days,
    String? doubleMatchId,
    String lastDay,
    String serverTime,
    String timezone,
    String today,
    String weekStartsOn,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfPredictionWeekDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfPredictionWeekDto.copyWith.fieldName(...)`
class _$PredictionWeekDtoCWProxyImpl implements _$PredictionWeekDtoCWProxy {
  const _$PredictionWeekDtoCWProxyImpl(this._value);

  final PredictionWeekDto _value;

  @override
  PredictionWeekDto days(List<PredictionWeekDayDto> days) => this(days: days);

  @override
  PredictionWeekDto doubleMatchId(String? doubleMatchId) =>
      this(doubleMatchId: doubleMatchId);

  @override
  PredictionWeekDto lastDay(String lastDay) => this(lastDay: lastDay);

  @override
  PredictionWeekDto serverTime(String serverTime) =>
      this(serverTime: serverTime);

  @override
  PredictionWeekDto timezone(String timezone) => this(timezone: timezone);

  @override
  PredictionWeekDto today(String today) => this(today: today);

  @override
  PredictionWeekDto weekStartsOn(String weekStartsOn) =>
      this(weekStartsOn: weekStartsOn);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `PredictionWeekDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// PredictionWeekDto(...).copyWith(id: 12, name: "My name")
  /// ````
  PredictionWeekDto call({
    Object? days = const $CopyWithPlaceholder(),
    Object? doubleMatchId = const $CopyWithPlaceholder(),
    Object? lastDay = const $CopyWithPlaceholder(),
    Object? serverTime = const $CopyWithPlaceholder(),
    Object? timezone = const $CopyWithPlaceholder(),
    Object? today = const $CopyWithPlaceholder(),
    Object? weekStartsOn = const $CopyWithPlaceholder(),
  }) {
    return PredictionWeekDto(
      days: days == const $CopyWithPlaceholder()
          ? _value.days
          // ignore: cast_nullable_to_non_nullable
          : days as List<PredictionWeekDayDto>,
      doubleMatchId: doubleMatchId == const $CopyWithPlaceholder()
          ? _value.doubleMatchId
          // ignore: cast_nullable_to_non_nullable
          : doubleMatchId as String?,
      lastDay: lastDay == const $CopyWithPlaceholder()
          ? _value.lastDay
          // ignore: cast_nullable_to_non_nullable
          : lastDay as String,
      serverTime: serverTime == const $CopyWithPlaceholder()
          ? _value.serverTime
          // ignore: cast_nullable_to_non_nullable
          : serverTime as String,
      timezone: timezone == const $CopyWithPlaceholder()
          ? _value.timezone
          // ignore: cast_nullable_to_non_nullable
          : timezone as String,
      today: today == const $CopyWithPlaceholder()
          ? _value.today
          // ignore: cast_nullable_to_non_nullable
          : today as String,
      weekStartsOn: weekStartsOn == const $CopyWithPlaceholder()
          ? _value.weekStartsOn
          // ignore: cast_nullable_to_non_nullable
          : weekStartsOn as String,
    );
  }
}

extension $PredictionWeekDtoCopyWith on PredictionWeekDto {
  /// Returns a callable class that can be used as follows: `instanceOfPredictionWeekDto.copyWith(...)` or like so:`instanceOfPredictionWeekDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PredictionWeekDtoCWProxy get copyWith =>
      _$PredictionWeekDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PredictionWeekDto _$PredictionWeekDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('PredictionWeekDto', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'days',
          'doubleMatchId',
          'lastDay',
          'serverTime',
          'timezone',
          'today',
          'weekStartsOn',
        ],
      );
      final val = PredictionWeekDto(
        days: $checkedConvert(
          'days',
          (v) => (v as List<dynamic>)
              .map(
                (e) => PredictionWeekDayDto.fromJson(e as Map<String, dynamic>),
              )
              .toList(),
        ),
        doubleMatchId: $checkedConvert('doubleMatchId', (v) => v as String?),
        lastDay: $checkedConvert('lastDay', (v) => v as String),
        serverTime: $checkedConvert('serverTime', (v) => v as String),
        timezone: $checkedConvert('timezone', (v) => v as String),
        today: $checkedConvert('today', (v) => v as String),
        weekStartsOn: $checkedConvert('weekStartsOn', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$PredictionWeekDtoToJson(PredictionWeekDto instance) =>
    <String, dynamic>{
      'days': instance.days.map((e) => e.toJson()).toList(),
      'doubleMatchId': instance.doubleMatchId,
      'lastDay': instance.lastDay,
      'serverTime': instance.serverTime,
      'timezone': instance.timezone,
      'today': instance.today,
      'weekStartsOn': instance.weekStartsOn,
    };
