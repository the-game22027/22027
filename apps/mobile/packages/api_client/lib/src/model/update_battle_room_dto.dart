//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:api_client/src/model/room_segment_choice_dto.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'update_battle_room_dto.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class UpdateBattleRoomDto {
  /// Returns a new [UpdateBattleRoomDto] instance.
  UpdateBattleRoomDto({
    this.difficultyLevel,

    this.gameType,

    this.segments,

    this.topics,
  });

  @JsonKey(
    name: r'difficultyLevel',
    required: false,
    includeIfNull: false,
    unknownEnumValue:
        UpdateBattleRoomDtoDifficultyLevelEnum.unknownDefaultOpenApi,
  )
  final UpdateBattleRoomDtoDifficultyLevelEnum? difficultyLevel;

  /// A one-game list; `segments` wins when both are sent.
  @JsonKey(
    name: r'gameType',
    required: false,
    includeIfNull: false,
    unknownEnumValue: UpdateBattleRoomDtoGameTypeEnum.unknownDefaultOpenApi,
  )
  final UpdateBattleRoomDtoGameTypeEnum? gameType;

  /// The games in order, up to `rooms.segments.maxSegments` (`400 INVALID_SEGMENTS` past the limits).
  @JsonKey(name: r'segments', required: false, includeIfNull: false)
  final List<RoomSegmentChoiceDto>? segments;

  /// Topic slugs from `GET /v1/battle-topics`; a round plays when it has any of them (08 §8.1). `[]` = General. Up to `rooms.maxTopics`, none twice (`400 INVALID_TOPICS`, also for an unknown slug).
  @JsonKey(name: r'topics', required: false, includeIfNull: false)
  final List<String>? topics;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UpdateBattleRoomDto &&
          other.difficultyLevel == difficultyLevel &&
          other.gameType == gameType &&
          other.segments == segments &&
          other.topics == topics;

  @override
  int get hashCode =>
      difficultyLevel.hashCode +
      gameType.hashCode +
      segments.hashCode +
      topics.hashCode;

  factory UpdateBattleRoomDto.fromJson(Map<String, dynamic> json) =>
      _$UpdateBattleRoomDtoFromJson(json);

  Map<String, dynamic> toJson() => _$UpdateBattleRoomDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum UpdateBattleRoomDtoDifficultyLevelEnum {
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

  const UpdateBattleRoomDtoDifficultyLevelEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

/// A one-game list; `segments` wins when both are sent.
enum UpdateBattleRoomDtoGameTypeEnum {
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

  const UpdateBattleRoomDtoGameTypeEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
