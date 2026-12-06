// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'room_segment_choice_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RoomSegmentChoiceDtoCWProxy {
  RoomSegmentChoiceDto gameType(RoomSegmentChoiceDtoGameTypeEnum gameType);

  RoomSegmentChoiceDto roundCount(num? roundCount);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RoomSegmentChoiceDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RoomSegmentChoiceDto(...).copyWith(id: 12, name: "My name")
  /// ````
  RoomSegmentChoiceDto call({
    RoomSegmentChoiceDtoGameTypeEnum gameType,
    num? roundCount,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfRoomSegmentChoiceDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfRoomSegmentChoiceDto.copyWith.fieldName(...)`
class _$RoomSegmentChoiceDtoCWProxyImpl
    implements _$RoomSegmentChoiceDtoCWProxy {
  const _$RoomSegmentChoiceDtoCWProxyImpl(this._value);

  final RoomSegmentChoiceDto _value;

  @override
  RoomSegmentChoiceDto gameType(RoomSegmentChoiceDtoGameTypeEnum gameType) =>
      this(gameType: gameType);

  @override
  RoomSegmentChoiceDto roundCount(num? roundCount) =>
      this(roundCount: roundCount);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RoomSegmentChoiceDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RoomSegmentChoiceDto(...).copyWith(id: 12, name: "My name")
  /// ````
  RoomSegmentChoiceDto call({
    Object? gameType = const $CopyWithPlaceholder(),
    Object? roundCount = const $CopyWithPlaceholder(),
  }) {
    return RoomSegmentChoiceDto(
      gameType: gameType == const $CopyWithPlaceholder()
          ? _value.gameType
          // ignore: cast_nullable_to_non_nullable
          : gameType as RoomSegmentChoiceDtoGameTypeEnum,
      roundCount: roundCount == const $CopyWithPlaceholder()
          ? _value.roundCount
          // ignore: cast_nullable_to_non_nullable
          : roundCount as num?,
    );
  }
}

extension $RoomSegmentChoiceDtoCopyWith on RoomSegmentChoiceDto {
  /// Returns a callable class that can be used as follows: `instanceOfRoomSegmentChoiceDto.copyWith(...)` or like so:`instanceOfRoomSegmentChoiceDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RoomSegmentChoiceDtoCWProxy get copyWith =>
      _$RoomSegmentChoiceDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RoomSegmentChoiceDto _$RoomSegmentChoiceDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('RoomSegmentChoiceDto', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['gameType']);
  final val = RoomSegmentChoiceDto(
    gameType: $checkedConvert(
      'gameType',
      (v) => $enumDecode(
        _$RoomSegmentChoiceDtoGameTypeEnumEnumMap,
        v,
        unknownValue: RoomSegmentChoiceDtoGameTypeEnum.unknownDefaultOpenApi,
      ),
    ),
    roundCount: $checkedConvert('roundCount', (v) => v as num?),
  );
  return val;
});

Map<String, dynamic> _$RoomSegmentChoiceDtoToJson(
  RoomSegmentChoiceDto instance,
) => <String, dynamic>{
  'gameType': _$RoomSegmentChoiceDtoGameTypeEnumEnumMap[instance.gameType]!,
  'roundCount': ?instance.roundCount,
};

const _$RoomSegmentChoiceDtoGameTypeEnumEnumMap = {
  RoomSegmentChoiceDtoGameTypeEnum.BUZZER: 'BUZZER',
  RoomSegmentChoiceDtoGameTypeEnum.CAREER: 'CAREER',
  RoomSegmentChoiceDtoGameTypeEnum.WHO_IS_PLAYER: 'WHO_IS_PLAYER',
  RoomSegmentChoiceDtoGameTypeEnum.GRID: 'GRID',
  RoomSegmentChoiceDtoGameTypeEnum.MINES: 'MINES',
  RoomSegmentChoiceDtoGameTypeEnum.AUCTION: 'AUCTION',
  RoomSegmentChoiceDtoGameTypeEnum.VAULT: 'VAULT',
  RoomSegmentChoiceDtoGameTypeEnum.HEX: 'HEX',
  RoomSegmentChoiceDtoGameTypeEnum.LINEUP: 'LINEUP',
  RoomSegmentChoiceDtoGameTypeEnum.ONE_TWO: 'ONE_TWO',
  RoomSegmentChoiceDtoGameTypeEnum.BRIDGE: 'BRIDGE',
  RoomSegmentChoiceDtoGameTypeEnum.THREAD: 'THREAD',
  RoomSegmentChoiceDtoGameTypeEnum.IMPOSTER: 'IMPOSTER',
  RoomSegmentChoiceDtoGameTypeEnum.HIGH_PRESS: 'HIGH_PRESS',
  RoomSegmentChoiceDtoGameTypeEnum.RADAR: 'RADAR',
  RoomSegmentChoiceDtoGameTypeEnum.EXCLUSIVE: 'EXCLUSIVE',
  RoomSegmentChoiceDtoGameTypeEnum.WHO_HOLDS: 'WHO_HOLDS',
  RoomSegmentChoiceDtoGameTypeEnum.FORGED: 'FORGED',
  RoomSegmentChoiceDtoGameTypeEnum.SIEGE: 'SIEGE',
  RoomSegmentChoiceDtoGameTypeEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
