// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'room_segment_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RoomSegmentDtoCWProxy {
  RoomSegmentDto gameType(RoomSegmentDtoGameTypeEnum gameType);

  RoomSegmentDto roundCount(num roundCount);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RoomSegmentDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RoomSegmentDto(...).copyWith(id: 12, name: "My name")
  /// ````
  RoomSegmentDto call({RoomSegmentDtoGameTypeEnum gameType, num roundCount});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfRoomSegmentDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfRoomSegmentDto.copyWith.fieldName(...)`
class _$RoomSegmentDtoCWProxyImpl implements _$RoomSegmentDtoCWProxy {
  const _$RoomSegmentDtoCWProxyImpl(this._value);

  final RoomSegmentDto _value;

  @override
  RoomSegmentDto gameType(RoomSegmentDtoGameTypeEnum gameType) =>
      this(gameType: gameType);

  @override
  RoomSegmentDto roundCount(num roundCount) => this(roundCount: roundCount);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RoomSegmentDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RoomSegmentDto(...).copyWith(id: 12, name: "My name")
  /// ````
  RoomSegmentDto call({
    Object? gameType = const $CopyWithPlaceholder(),
    Object? roundCount = const $CopyWithPlaceholder(),
  }) {
    return RoomSegmentDto(
      gameType: gameType == const $CopyWithPlaceholder()
          ? _value.gameType
          // ignore: cast_nullable_to_non_nullable
          : gameType as RoomSegmentDtoGameTypeEnum,
      roundCount: roundCount == const $CopyWithPlaceholder()
          ? _value.roundCount
          // ignore: cast_nullable_to_non_nullable
          : roundCount as num,
    );
  }
}

extension $RoomSegmentDtoCopyWith on RoomSegmentDto {
  /// Returns a callable class that can be used as follows: `instanceOfRoomSegmentDto.copyWith(...)` or like so:`instanceOfRoomSegmentDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RoomSegmentDtoCWProxy get copyWith => _$RoomSegmentDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RoomSegmentDto _$RoomSegmentDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('RoomSegmentDto', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['gameType', 'roundCount']);
      final val = RoomSegmentDto(
        gameType: $checkedConvert(
          'gameType',
          (v) => $enumDecode(
            _$RoomSegmentDtoGameTypeEnumEnumMap,
            v,
            unknownValue: RoomSegmentDtoGameTypeEnum.unknownDefaultOpenApi,
          ),
        ),
        roundCount: $checkedConvert('roundCount', (v) => v as num),
      );
      return val;
    });

Map<String, dynamic> _$RoomSegmentDtoToJson(RoomSegmentDto instance) =>
    <String, dynamic>{
      'gameType': _$RoomSegmentDtoGameTypeEnumEnumMap[instance.gameType]!,
      'roundCount': instance.roundCount,
    };

const _$RoomSegmentDtoGameTypeEnumEnumMap = {
  RoomSegmentDtoGameTypeEnum.BUZZER: 'BUZZER',
  RoomSegmentDtoGameTypeEnum.CAREER: 'CAREER',
  RoomSegmentDtoGameTypeEnum.WHO_IS_PLAYER: 'WHO_IS_PLAYER',
  RoomSegmentDtoGameTypeEnum.GRID: 'GRID',
  RoomSegmentDtoGameTypeEnum.MINES: 'MINES',
  RoomSegmentDtoGameTypeEnum.AUCTION: 'AUCTION',
  RoomSegmentDtoGameTypeEnum.VAULT: 'VAULT',
  RoomSegmentDtoGameTypeEnum.HEX: 'HEX',
  RoomSegmentDtoGameTypeEnum.LINEUP: 'LINEUP',
  RoomSegmentDtoGameTypeEnum.ONE_TWO: 'ONE_TWO',
  RoomSegmentDtoGameTypeEnum.BRIDGE: 'BRIDGE',
  RoomSegmentDtoGameTypeEnum.THREAD: 'THREAD',
  RoomSegmentDtoGameTypeEnum.IMPOSTER: 'IMPOSTER',
  RoomSegmentDtoGameTypeEnum.HIGH_PRESS: 'HIGH_PRESS',
  RoomSegmentDtoGameTypeEnum.RADAR: 'RADAR',
  RoomSegmentDtoGameTypeEnum.EXCLUSIVE: 'EXCLUSIVE',
  RoomSegmentDtoGameTypeEnum.WHO_HOLDS: 'WHO_HOLDS',
  RoomSegmentDtoGameTypeEnum.FORGED: 'FORGED',
  RoomSegmentDtoGameTypeEnum.SIEGE: 'SIEGE',
  RoomSegmentDtoGameTypeEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};
