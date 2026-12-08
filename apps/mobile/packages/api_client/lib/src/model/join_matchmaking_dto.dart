//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'join_matchmaking_dto.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class JoinMatchmakingDto {
  /// Returns a new [JoinMatchmakingDto] instance.
  JoinMatchmakingDto({this.gameType});

  /// Leave out for the random match of segments (08 §19.3). A game only where `singleGameQueues` is on (development).
  @JsonKey(
    name: r'gameType',
    required: false,
    includeIfNull: false,
    unknownEnumValue: JoinMatchmakingDtoGameTypeEnum.unknownDefaultOpenApi,
  )
  final JoinMatchmakingDtoGameTypeEnum? gameType;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is JoinMatchmakingDto && other.gameType == gameType;

  @override
  int get hashCode => gameType.hashCode;

  factory JoinMatchmakingDto.fromJson(Map<String, dynamic> json) =>
      _$JoinMatchmakingDtoFromJson(json);

  Map<String, dynamic> toJson() => _$JoinMatchmakingDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

/// Leave out for the random match of segments (08 §19.3). A game only where `singleGameQueues` is on (development).
enum JoinMatchmakingDtoGameTypeEnum {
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

  const JoinMatchmakingDtoGameTypeEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
