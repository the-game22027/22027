// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'battle_room_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$BattleRoomDtoCWProxy {
  BattleRoomDto code(String code);

  BattleRoomDto createdAt(String createdAt);

  BattleRoomDto currentBattleId(String? currentBattleId);

  BattleRoomDto difficultyLevel(
    BattleRoomDtoDifficultyLevelEnum difficultyLevel,
  );

  BattleRoomDto expiresAt(String expiresAt);

  BattleRoomDto gameType(BattleRoomDtoGameTypeEnum gameType);

  BattleRoomDto host(PublicUserDto host);

  BattleRoomDto id(String id);

  BattleRoomDto inviteUrl(String inviteUrl);

  BattleRoomDto maxPlayers(num maxPlayers);

  BattleRoomDto members(List<BattleRoomMemberDto> members);

  BattleRoomDto segments(List<RoomSegmentDto> segments);

  BattleRoomDto status(BattleRoomDtoStatusEnum status);

  BattleRoomDto topics(List<String> topics);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `BattleRoomDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// BattleRoomDto(...).copyWith(id: 12, name: "My name")
  /// ````
  BattleRoomDto call({
    String code,
    String createdAt,
    String? currentBattleId,
    BattleRoomDtoDifficultyLevelEnum difficultyLevel,
    String expiresAt,
    BattleRoomDtoGameTypeEnum gameType,
    PublicUserDto host,
    String id,
    String inviteUrl,
    num maxPlayers,
    List<BattleRoomMemberDto> members,
    List<RoomSegmentDto> segments,
    BattleRoomDtoStatusEnum status,
    List<String> topics,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfBattleRoomDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfBattleRoomDto.copyWith.fieldName(...)`
class _$BattleRoomDtoCWProxyImpl implements _$BattleRoomDtoCWProxy {
  const _$BattleRoomDtoCWProxyImpl(this._value);

  final BattleRoomDto _value;

  @override
  BattleRoomDto code(String code) => this(code: code);

  @override
  BattleRoomDto createdAt(String createdAt) => this(createdAt: createdAt);

  @override
  BattleRoomDto currentBattleId(String? currentBattleId) =>
      this(currentBattleId: currentBattleId);

  @override
  BattleRoomDto difficultyLevel(
    BattleRoomDtoDifficultyLevelEnum difficultyLevel,
  ) => this(difficultyLevel: difficultyLevel);

  @override
  BattleRoomDto expiresAt(String expiresAt) => this(expiresAt: expiresAt);

  @override
  BattleRoomDto gameType(BattleRoomDtoGameTypeEnum gameType) =>
      this(gameType: gameType);

  @override
  BattleRoomDto host(PublicUserDto host) => this(host: host);

  @override
  BattleRoomDto id(String id) => this(id: id);

  @override
  BattleRoomDto inviteUrl(String inviteUrl) => this(inviteUrl: inviteUrl);

  @override
  BattleRoomDto maxPlayers(num maxPlayers) => this(maxPlayers: maxPlayers);

  @override
  BattleRoomDto members(List<BattleRoomMemberDto> members) =>
      this(members: members);

  @override
  BattleRoomDto segments(List<RoomSegmentDto> segments) =>
      this(segments: segments);

  @override
  BattleRoomDto status(BattleRoomDtoStatusEnum status) => this(status: status);

  @override
  BattleRoomDto topics(List<String> topics) => this(topics: topics);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `BattleRoomDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// BattleRoomDto(...).copyWith(id: 12, name: "My name")
  /// ````
  BattleRoomDto call({
    Object? code = const $CopyWithPlaceholder(),
    Object? createdAt = const $CopyWithPlaceholder(),
    Object? currentBattleId = const $CopyWithPlaceholder(),
    Object? difficultyLevel = const $CopyWithPlaceholder(),
    Object? expiresAt = const $CopyWithPlaceholder(),
    Object? gameType = const $CopyWithPlaceholder(),
    Object? host = const $CopyWithPlaceholder(),
    Object? id = const $CopyWithPlaceholder(),
    Object? inviteUrl = const $CopyWithPlaceholder(),
    Object? maxPlayers = const $CopyWithPlaceholder(),
    Object? members = const $CopyWithPlaceholder(),
    Object? segments = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
    Object? topics = const $CopyWithPlaceholder(),
  }) {
    return BattleRoomDto(
      code: code == const $CopyWithPlaceholder()
          ? _value.code
          // ignore: cast_nullable_to_non_nullable
          : code as String,
      createdAt: createdAt == const $CopyWithPlaceholder()
          ? _value.createdAt
          // ignore: cast_nullable_to_non_nullable
          : createdAt as String,
      currentBattleId: currentBattleId == const $CopyWithPlaceholder()
          ? _value.currentBattleId
          // ignore: cast_nullable_to_non_nullable
          : currentBattleId as String?,
      difficultyLevel: difficultyLevel == const $CopyWithPlaceholder()
          ? _value.difficultyLevel
          // ignore: cast_nullable_to_non_nullable
          : difficultyLevel as BattleRoomDtoDifficultyLevelEnum,
      expiresAt: expiresAt == const $CopyWithPlaceholder()
          ? _value.expiresAt
          // ignore: cast_nullable_to_non_nullable
          : expiresAt as String,
      gameType: gameType == const $CopyWithPlaceholder()
          ? _value.gameType
          // ignore: cast_nullable_to_non_nullable
          : gameType as BattleRoomDtoGameTypeEnum,
      host: host == const $CopyWithPlaceholder()
          ? _value.host
          // ignore: cast_nullable_to_non_nullable
          : host as PublicUserDto,
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      inviteUrl: inviteUrl == const $CopyWithPlaceholder()
          ? _value.inviteUrl
          // ignore: cast_nullable_to_non_nullable
          : inviteUrl as String,
      maxPlayers: maxPlayers == const $CopyWithPlaceholder()
          ? _value.maxPlayers
          // ignore: cast_nullable_to_non_nullable
          : maxPlayers as num,
      members: members == const $CopyWithPlaceholder()
          ? _value.members
          // ignore: cast_nullable_to_non_nullable
          : members as List<BattleRoomMemberDto>,
      segments: segments == const $CopyWithPlaceholder()
          ? _value.segments
          // ignore: cast_nullable_to_non_nullable
          : segments as List<RoomSegmentDto>,
      status: status == const $CopyWithPlaceholder()
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as BattleRoomDtoStatusEnum,
      topics: topics == const $CopyWithPlaceholder()
          ? _value.topics
          // ignore: cast_nullable_to_non_nullable
          : topics as List<String>,
    );
  }
}

extension $BattleRoomDtoCopyWith on BattleRoomDto {
  /// Returns a callable class that can be used as follows: `instanceOfBattleRoomDto.copyWith(...)` or like so:`instanceOfBattleRoomDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$BattleRoomDtoCWProxy get copyWith => _$BattleRoomDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BattleRoomDto _$BattleRoomDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('BattleRoomDto', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'code',
      'createdAt',
      'currentBattleId',
      'difficultyLevel',
      'expiresAt',
      'gameType',
      'host',
      'id',
      'inviteUrl',
      'maxPlayers',
      'members',
      'segments',
      'status',
      'topics',
    ],
  );
  final val = BattleRoomDto(
    code: $checkedConvert('code', (v) => v as String),
    createdAt: $checkedConvert('createdAt', (v) => v as String),
    currentBattleId: $checkedConvert('currentBattleId', (v) => v as String?),
    difficultyLevel: $checkedConvert(
      'difficultyLevel',
      (v) => $enumDecode(
        _$BattleRoomDtoDifficultyLevelEnumEnumMap,
        v,
        unknownValue: BattleRoomDtoDifficultyLevelEnum.unknownDefaultOpenApi,
      ),
    ),
    expiresAt: $checkedConvert('expiresAt', (v) => v as String),
    gameType: $checkedConvert(
      'gameType',
      (v) => $enumDecode(
        _$BattleRoomDtoGameTypeEnumEnumMap,
        v,
        unknownValue: BattleRoomDtoGameTypeEnum.unknownDefaultOpenApi,
      ),
    ),
    host: $checkedConvert(
      'host',
      (v) => PublicUserDto.fromJson(v as Map<String, dynamic>),
    ),
    id: $checkedConvert('id', (v) => v as String),
    inviteUrl: $checkedConvert('inviteUrl', (v) => v as String),
    maxPlayers: $checkedConvert('maxPlayers', (v) => v as num),
    members: $checkedConvert(
      'members',
      (v) => (v as List<dynamic>)
          .map((e) => BattleRoomMemberDto.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
    segments: $checkedConvert(
      'segments',
      (v) => (v as List<dynamic>)
          .map((e) => RoomSegmentDto.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
    status: $checkedConvert(
      'status',
      (v) => $enumDecode(
        _$BattleRoomDtoStatusEnumEnumMap,
        v,
        unknownValue: BattleRoomDtoStatusEnum.unknownDefaultOpenApi,
      ),
    ),
    topics: $checkedConvert(
      'topics',
      (v) => (v as List<dynamic>).map((e) => e as String).toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$BattleRoomDtoToJson(BattleRoomDto instance) =>
    <String, dynamic>{
      'code': instance.code,
      'createdAt': instance.createdAt,
      'currentBattleId': instance.currentBattleId,
      'difficultyLevel':
          _$BattleRoomDtoDifficultyLevelEnumEnumMap[instance.difficultyLevel]!,
      'expiresAt': instance.expiresAt,
      'gameType': _$BattleRoomDtoGameTypeEnumEnumMap[instance.gameType]!,
      'host': instance.host.toJson(),
      'id': instance.id,
      'inviteUrl': instance.inviteUrl,
      'maxPlayers': instance.maxPlayers,
      'members': instance.members.map((e) => e.toJson()).toList(),
      'segments': instance.segments.map((e) => e.toJson()).toList(),
      'status': _$BattleRoomDtoStatusEnumEnumMap[instance.status]!,
      'topics': instance.topics,
    };

const _$BattleRoomDtoDifficultyLevelEnumEnumMap = {
  BattleRoomDtoDifficultyLevelEnum.MIXED: 'MIXED',
  BattleRoomDtoDifficultyLevelEnum.EASY: 'EASY',
  BattleRoomDtoDifficultyLevelEnum.MEDIUM: 'MEDIUM',
  BattleRoomDtoDifficultyLevelEnum.HARD: 'HARD',
  BattleRoomDtoDifficultyLevelEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};

const _$BattleRoomDtoGameTypeEnumEnumMap = {
  BattleRoomDtoGameTypeEnum.BUZZER: 'BUZZER',
  BattleRoomDtoGameTypeEnum.CAREER: 'CAREER',
  BattleRoomDtoGameTypeEnum.WHO_IS_PLAYER: 'WHO_IS_PLAYER',
  BattleRoomDtoGameTypeEnum.GRID: 'GRID',
  BattleRoomDtoGameTypeEnum.MINES: 'MINES',
  BattleRoomDtoGameTypeEnum.AUCTION: 'AUCTION',
  BattleRoomDtoGameTypeEnum.VAULT: 'VAULT',
  BattleRoomDtoGameTypeEnum.HEX: 'HEX',
  BattleRoomDtoGameTypeEnum.LINEUP: 'LINEUP',
  BattleRoomDtoGameTypeEnum.ONE_TWO: 'ONE_TWO',
  BattleRoomDtoGameTypeEnum.BRIDGE: 'BRIDGE',
  BattleRoomDtoGameTypeEnum.THREAD: 'THREAD',
  BattleRoomDtoGameTypeEnum.IMPOSTER: 'IMPOSTER',
  BattleRoomDtoGameTypeEnum.HIGH_PRESS: 'HIGH_PRESS',
  BattleRoomDtoGameTypeEnum.RADAR: 'RADAR',
  BattleRoomDtoGameTypeEnum.EXCLUSIVE: 'EXCLUSIVE',
  BattleRoomDtoGameTypeEnum.WHO_HOLDS: 'WHO_HOLDS',
  BattleRoomDtoGameTypeEnum.FORGED: 'FORGED',
  BattleRoomDtoGameTypeEnum.SIEGE: 'SIEGE',
  BattleRoomDtoGameTypeEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};

const _$BattleRoomDtoStatusEnumEnumMap = {
  BattleRoomDtoStatusEnum.LOBBY: 'LOBBY',
  BattleRoomDtoStatusEnum.IN_BATTLE: 'IN_BATTLE',
  BattleRoomDtoStatusEnum.CLOSED: 'CLOSED',
  BattleRoomDtoStatusEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};
