//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:api_client/src/model/battle_room_member_dto.dart';
import 'package:api_client/src/model/public_user_dto.dart';
import 'package:api_client/src/model/room_segment_dto.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'battle_room_dto.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class BattleRoomDto {
  /// Returns a new [BattleRoomDto] instance.
  BattleRoomDto({
    required this.code,

    required this.createdAt,

    required this.currentBattleId,

    required this.difficultyLevel,

    required this.expiresAt,

    required this.gameType,

    required this.host,

    required this.id,

    required this.inviteUrl,

    required this.maxPlayers,

    required this.members,

    required this.segments,

    required this.status,

    required this.topics,
  });

  @JsonKey(name: r'code', required: true, includeIfNull: false)
  final String code;

  @JsonKey(name: r'createdAt', required: true, includeIfNull: false)
  final String createdAt;

  @JsonKey(name: r'currentBattleId', required: true, includeIfNull: true)
  final String? currentBattleId;

  @JsonKey(
    name: r'difficultyLevel',
    required: true,
    includeIfNull: false,
    unknownEnumValue: BattleRoomDtoDifficultyLevelEnum.unknownDefaultOpenApi,
  )
  final BattleRoomDtoDifficultyLevelEnum difficultyLevel;

  @JsonKey(name: r'expiresAt', required: true, includeIfNull: false)
  final String expiresAt;

  /// The first segment's game.
  @JsonKey(
    name: r'gameType',
    required: true,
    includeIfNull: false,
    unknownEnumValue: BattleRoomDtoGameTypeEnum.unknownDefaultOpenApi,
  )
  final BattleRoomDtoGameTypeEnum gameType;

  @JsonKey(name: r'host', required: true, includeIfNull: false)
  final PublicUserDto host;

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  /// The room link to share, `https://<links host>/r/<code>` (03 §3.6).
  @JsonKey(name: r'inviteUrl', required: true, includeIfNull: false)
  final String inviteUrl;

  @JsonKey(name: r'maxPlayers', required: true, includeIfNull: false)
  final num maxPlayers;

  @JsonKey(name: r'members', required: true, includeIfNull: false)
  final List<BattleRoomMemberDto> members;

  /// The games in order, each with the questions it plays (08 §19.4).
  @JsonKey(name: r'segments', required: true, includeIfNull: false)
  final List<RoomSegmentDto> segments;

  @JsonKey(
    name: r'status',
    required: true,
    includeIfNull: false,
    unknownEnumValue: BattleRoomDtoStatusEnum.unknownDefaultOpenApi,
  )
  final BattleRoomDtoStatusEnum status;

  /// Empty = General.
  @JsonKey(name: r'topics', required: true, includeIfNull: false)
  final List<String> topics;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BattleRoomDto &&
          other.code == code &&
          other.createdAt == createdAt &&
          other.currentBattleId == currentBattleId &&
          other.difficultyLevel == difficultyLevel &&
          other.expiresAt == expiresAt &&
          other.gameType == gameType &&
          other.host == host &&
          other.id == id &&
          other.inviteUrl == inviteUrl &&
          other.maxPlayers == maxPlayers &&
          other.members == members &&
          other.segments == segments &&
          other.status == status &&
          other.topics == topics;

  @override
  int get hashCode =>
      code.hashCode +
      createdAt.hashCode +
      (currentBattleId == null ? 0 : currentBattleId.hashCode) +
      difficultyLevel.hashCode +
      expiresAt.hashCode +
      gameType.hashCode +
      host.hashCode +
      id.hashCode +
      inviteUrl.hashCode +
      maxPlayers.hashCode +
      members.hashCode +
      segments.hashCode +
      status.hashCode +
      topics.hashCode;

  factory BattleRoomDto.fromJson(Map<String, dynamic> json) =>
      _$BattleRoomDtoFromJson(json);

  Map<String, dynamic> toJson() => _$BattleRoomDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum BattleRoomDtoDifficultyLevelEnum {
  @JsonValue(r'MIXED')
  MIXED(r'MIXED'),
  @JsonValue(r'EASY')
  EASY(r'EASY'),
  @JsonValue(r'MEDIUM')
  MEDIUM(r'MEDIUM'),
  @JsonValue(r'HARD')
  HARD(r'HARD'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const BattleRoomDtoDifficultyLevelEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

/// The first segment's game.
enum BattleRoomDtoGameTypeEnum {
  @JsonValue(r'BUZZER')
  BUZZER(r'BUZZER'),
  @JsonValue(r'CAREER')
  CAREER(r'CAREER'),
  @JsonValue(r'WHO_IS_PLAYER')
  WHO_IS_PLAYER(r'WHO_IS_PLAYER'),
  @JsonValue(r'GRID')
  GRID(r'GRID'),
  @JsonValue(r'MINES')
  MINES(r'MINES'),
  @JsonValue(r'AUCTION')
  AUCTION(r'AUCTION'),
  @JsonValue(r'VAULT')
  VAULT(r'VAULT'),
  @JsonValue(r'HEX')
  HEX(r'HEX'),
  @JsonValue(r'LINEUP')
  LINEUP(r'LINEUP'),
  @JsonValue(r'ONE_TWO')
  ONE_TWO(r'ONE_TWO'),
  @JsonValue(r'BRIDGE')
  BRIDGE(r'BRIDGE'),
  @JsonValue(r'THREAD')
  THREAD(r'THREAD'),
  @JsonValue(r'IMPOSTER')
  IMPOSTER(r'IMPOSTER'),
  @JsonValue(r'HIGH_PRESS')
  HIGH_PRESS(r'HIGH_PRESS'),
  @JsonValue(r'RADAR')
  RADAR(r'RADAR'),
  @JsonValue(r'EXCLUSIVE')
  EXCLUSIVE(r'EXCLUSIVE'),
  @JsonValue(r'WHO_HOLDS')
  WHO_HOLDS(r'WHO_HOLDS'),
  @JsonValue(r'FORGED')
  FORGED(r'FORGED'),
  @JsonValue(r'SIEGE')
  SIEGE(r'SIEGE'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const BattleRoomDtoGameTypeEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

enum BattleRoomDtoStatusEnum {
  @JsonValue(r'LOBBY')
  LOBBY(r'LOBBY'),
  @JsonValue(r'IN_BATTLE')
  IN_BATTLE(r'IN_BATTLE'),
  @JsonValue(r'CLOSED')
  CLOSED(r'CLOSED'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const BattleRoomDtoStatusEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
