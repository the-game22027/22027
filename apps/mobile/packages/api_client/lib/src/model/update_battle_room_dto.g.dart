// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_battle_room_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$UpdateBattleRoomDtoCWProxy {
  UpdateBattleRoomDto difficultyLevel(
    UpdateBattleRoomDtoDifficultyLevelEnum? difficultyLevel,
  );

  UpdateBattleRoomDto gameType(UpdateBattleRoomDtoGameTypeEnum? gameType);

  UpdateBattleRoomDto segments(List<RoomSegmentChoiceDto>? segments);

  UpdateBattleRoomDto topics(List<String>? topics);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `UpdateBattleRoomDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// UpdateBattleRoomDto(...).copyWith(id: 12, name: "My name")
  /// ````
  UpdateBattleRoomDto call({
    UpdateBattleRoomDtoDifficultyLevelEnum? difficultyLevel,
    UpdateBattleRoomDtoGameTypeEnum? gameType,
    List<RoomSegmentChoiceDto>? segments,
    List<String>? topics,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfUpdateBattleRoomDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfUpdateBattleRoomDto.copyWith.fieldName(...)`
class _$UpdateBattleRoomDtoCWProxyImpl implements _$UpdateBattleRoomDtoCWProxy {
  const _$UpdateBattleRoomDtoCWProxyImpl(this._value);

  final UpdateBattleRoomDto _value;

  @override
  UpdateBattleRoomDto difficultyLevel(
    UpdateBattleRoomDtoDifficultyLevelEnum? difficultyLevel,
  ) => this(difficultyLevel: difficultyLevel);

  @override
  UpdateBattleRoomDto gameType(UpdateBattleRoomDtoGameTypeEnum? gameType) =>
      this(gameType: gameType);

  @override
  UpdateBattleRoomDto segments(List<RoomSegmentChoiceDto>? segments) =>
      this(segments: segments);

  @override
  UpdateBattleRoomDto topics(List<String>? topics) => this(topics: topics);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `UpdateBattleRoomDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// UpdateBattleRoomDto(...).copyWith(id: 12, name: "My name")
  /// ````
  UpdateBattleRoomDto call({
    Object? difficultyLevel = const $CopyWithPlaceholder(),
    Object? gameType = const $CopyWithPlaceholder(),
    Object? segments = const $CopyWithPlaceholder(),
    Object? topics = const $CopyWithPlaceholder(),
  }) {
    return UpdateBattleRoomDto(
      difficultyLevel: difficultyLevel == const $CopyWithPlaceholder()
          ? _value.difficultyLevel
          // ignore: cast_nullable_to_non_nullable
          : difficultyLevel as UpdateBattleRoomDtoDifficultyLevelEnum?,
      gameType: gameType == const $CopyWithPlaceholder()
          ? _value.gameType
          // ignore: cast_nullable_to_non_nullable
          : gameType as UpdateBattleRoomDtoGameTypeEnum?,
      segments: segments == const $CopyWithPlaceholder()
          ? _value.segments
          // ignore: cast_nullable_to_non_nullable
          : segments as List<RoomSegmentChoiceDto>?,
      topics: topics == const $CopyWithPlaceholder()
          ? _value.topics
          // ignore: cast_nullable_to_non_nullable
          : topics as List<String>?,
    );
  }
}

extension $UpdateBattleRoomDtoCopyWith on UpdateBattleRoomDto {
  /// Returns a callable class that can be used as follows: `instanceOfUpdateBattleRoomDto.copyWith(...)` or like so:`instanceOfUpdateBattleRoomDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$UpdateBattleRoomDtoCWProxy get copyWith =>
      _$UpdateBattleRoomDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UpdateBattleRoomDto _$UpdateBattleRoomDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('UpdateBattleRoomDto', json, ($checkedConvert) {
      final val = UpdateBattleRoomDto(
        difficultyLevel: $checkedConvert(
          'difficultyLevel',
          (v) => $enumDecodeNullable(
            _$UpdateBattleRoomDtoDifficultyLevelEnumEnumMap,
            v,
            unknownValue:
                UpdateBattleRoomDtoDifficultyLevelEnum.unknownDefaultOpenApi,
          ),
        ),
        gameType: $checkedConvert(
          'gameType',
          (v) => $enumDecodeNullable(
            _$UpdateBattleRoomDtoGameTypeEnumEnumMap,
            v,
            unknownValue: UpdateBattleRoomDtoGameTypeEnum.unknownDefaultOpenApi,
          ),
        ),
        segments: $checkedConvert(
          'segments',
          (v) => (v as List<dynamic>?)
              ?.map(
                (e) => RoomSegmentChoiceDto.fromJson(e as Map<String, dynamic>),
              )
              .toList(),
        ),
        topics: $checkedConvert(
          'topics',
          (v) => (v as List<dynamic>?)?.map((e) => e as String).toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$UpdateBattleRoomDtoToJson(
  UpdateBattleRoomDto instance,
) => <String, dynamic>{
  'difficultyLevel':
      ?_$UpdateBattleRoomDtoDifficultyLevelEnumEnumMap[instance
          .difficultyLevel],
  'gameType': ?_$UpdateBattleRoomDtoGameTypeEnumEnumMap[instance.gameType],
  'segments': ?instance.segments?.map((e) => e.toJson()).toList(),
  'topics': ?instance.topics,
};

const _$UpdateBattleRoomDtoDifficultyLevelEnumEnumMap = {
  UpdateBattleRoomDtoDifficultyLevelEnum.MIXED: 'MIXED',
  UpdateBattleRoomDtoDifficultyLevelEnum.EASY: 'EASY',
  UpdateBattleRoomDtoDifficultyLevelEnum.MEDIUM: 'MEDIUM',
  UpdateBattleRoomDtoDifficultyLevelEnum.HARD: 'HARD',
  UpdateBattleRoomDtoDifficultyLevelEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};

const _$UpdateBattleRoomDtoGameTypeEnumEnumMap = {
  UpdateBattleRoomDtoGameTypeEnum.BUZZER: 'BUZZER',
  UpdateBattleRoomDtoGameTypeEnum.CAREER: 'CAREER',
  UpdateBattleRoomDtoGameTypeEnum.WHO_IS_PLAYER: 'WHO_IS_PLAYER',
  UpdateBattleRoomDtoGameTypeEnum.GRID: 'GRID',
  UpdateBattleRoomDtoGameTypeEnum.MINES: 'MINES',
  UpdateBattleRoomDtoGameTypeEnum.AUCTION: 'AUCTION',
  UpdateBattleRoomDtoGameTypeEnum.VAULT: 'VAULT',
  UpdateBattleRoomDtoGameTypeEnum.HEX: 'HEX',
  UpdateBattleRoomDtoGameTypeEnum.LINEUP: 'LINEUP',
  UpdateBattleRoomDtoGameTypeEnum.ONE_TWO: 'ONE_TWO',
  UpdateBattleRoomDtoGameTypeEnum.BRIDGE: 'BRIDGE',
  UpdateBattleRoomDtoGameTypeEnum.THREAD: 'THREAD',
  UpdateBattleRoomDtoGameTypeEnum.IMPOSTER: 'IMPOSTER',
  UpdateBattleRoomDtoGameTypeEnum.HIGH_PRESS: 'HIGH_PRESS',
  UpdateBattleRoomDtoGameTypeEnum.RADAR: 'RADAR',
  UpdateBattleRoomDtoGameTypeEnum.EXCLUSIVE: 'EXCLUSIVE',
  UpdateBattleRoomDtoGameTypeEnum.WHO_HOLDS: 'WHO_HOLDS',
  UpdateBattleRoomDtoGameTypeEnum.FORGED: 'FORGED',
  UpdateBattleRoomDtoGameTypeEnum.SIEGE: 'SIEGE',
  UpdateBattleRoomDtoGameTypeEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
