// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'match_event_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$MatchEventDtoCWProxy {
  MatchEventDto extraMinute(num? extraMinute);

  MatchEventDto minute(num minute);

  MatchEventDto playerName(String playerName);

  MatchEventDto relatedPlayerName(String? relatedPlayerName);

  MatchEventDto side(MatchEventDtoSideEnum side);

  MatchEventDto type(String type);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `MatchEventDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// MatchEventDto(...).copyWith(id: 12, name: "My name")
  /// ````
  MatchEventDto call({
    num? extraMinute,
    num minute,
    String playerName,
    String? relatedPlayerName,
    MatchEventDtoSideEnum side,
    String type,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfMatchEventDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfMatchEventDto.copyWith.fieldName(...)`
class _$MatchEventDtoCWProxyImpl implements _$MatchEventDtoCWProxy {
  const _$MatchEventDtoCWProxyImpl(this._value);

  final MatchEventDto _value;

  @override
  MatchEventDto extraMinute(num? extraMinute) => this(extraMinute: extraMinute);

  @override
  MatchEventDto minute(num minute) => this(minute: minute);

  @override
  MatchEventDto playerName(String playerName) => this(playerName: playerName);

  @override
  MatchEventDto relatedPlayerName(String? relatedPlayerName) =>
      this(relatedPlayerName: relatedPlayerName);

  @override
  MatchEventDto side(MatchEventDtoSideEnum side) => this(side: side);

  @override
  MatchEventDto type(String type) => this(type: type);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `MatchEventDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// MatchEventDto(...).copyWith(id: 12, name: "My name")
  /// ````
  MatchEventDto call({
    Object? extraMinute = const $CopyWithPlaceholder(),
    Object? minute = const $CopyWithPlaceholder(),
    Object? playerName = const $CopyWithPlaceholder(),
    Object? relatedPlayerName = const $CopyWithPlaceholder(),
    Object? side = const $CopyWithPlaceholder(),
    Object? type = const $CopyWithPlaceholder(),
  }) {
    return MatchEventDto(
      extraMinute: extraMinute == const $CopyWithPlaceholder()
          ? _value.extraMinute
          // ignore: cast_nullable_to_non_nullable
          : extraMinute as num?,
      minute: minute == const $CopyWithPlaceholder()
          ? _value.minute
          // ignore: cast_nullable_to_non_nullable
          : minute as num,
      playerName: playerName == const $CopyWithPlaceholder()
          ? _value.playerName
          // ignore: cast_nullable_to_non_nullable
          : playerName as String,
      relatedPlayerName: relatedPlayerName == const $CopyWithPlaceholder()
          ? _value.relatedPlayerName
          // ignore: cast_nullable_to_non_nullable
          : relatedPlayerName as String?,
      side: side == const $CopyWithPlaceholder()
          ? _value.side
          // ignore: cast_nullable_to_non_nullable
          : side as MatchEventDtoSideEnum,
      type: type == const $CopyWithPlaceholder()
          ? _value.type
          // ignore: cast_nullable_to_non_nullable
          : type as String,
    );
  }
}

extension $MatchEventDtoCopyWith on MatchEventDto {
  /// Returns a callable class that can be used as follows: `instanceOfMatchEventDto.copyWith(...)` or like so:`instanceOfMatchEventDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$MatchEventDtoCWProxy get copyWith => _$MatchEventDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MatchEventDto _$MatchEventDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('MatchEventDto', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'extraMinute',
          'minute',
          'playerName',
          'relatedPlayerName',
          'side',
          'type',
        ],
      );
      final val = MatchEventDto(
        extraMinute: $checkedConvert('extraMinute', (v) => v as num?),
        minute: $checkedConvert('minute', (v) => v as num),
        playerName: $checkedConvert('playerName', (v) => v as String),
        relatedPlayerName: $checkedConvert(
          'relatedPlayerName',
          (v) => v as String?,
        ),
        side: $checkedConvert(
          'side',
          (v) => $enumDecode(
            _$MatchEventDtoSideEnumEnumMap,
            v,
            unknownValue: MatchEventDtoSideEnum.unknownDefaultOpenApi,
          ),
        ),
        type: $checkedConvert('type', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$MatchEventDtoToJson(MatchEventDto instance) =>
    <String, dynamic>{
      'extraMinute': instance.extraMinute,
      'minute': instance.minute,
      'playerName': instance.playerName,
      'relatedPlayerName': instance.relatedPlayerName,
      'side': _$MatchEventDtoSideEnumEnumMap[instance.side]!,
      'type': instance.type,
    };

const _$MatchEventDtoSideEnumEnumMap = {
  MatchEventDtoSideEnum.HOME: 'HOME',
  MatchEventDtoSideEnum.AWAY: 'AWAY',
  MatchEventDtoSideEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};
