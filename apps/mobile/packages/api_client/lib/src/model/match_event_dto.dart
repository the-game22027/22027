//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'match_event_dto.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class MatchEventDto {
  /// Returns a new [MatchEventDto] instance.
  MatchEventDto({
    required this.extraMinute,

    required this.minute,

    required this.playerName,

    required this.relatedPlayerName,

    required this.side,

    required this.type,
  });

  @JsonKey(name: r'extraMinute', required: true, includeIfNull: true)
  final num? extraMinute;

  @JsonKey(name: r'minute', required: true, includeIfNull: false)
  final num minute;

  @JsonKey(name: r'playerName', required: true, includeIfNull: false)
  final String playerName;

  /// The assist of a goal, or the player who came off for a substitution.
  @JsonKey(name: r'relatedPlayerName', required: true, includeIfNull: true)
  final String? relatedPlayerName;

  @JsonKey(
    name: r'side',
    required: true,
    includeIfNull: false,
    unknownEnumValue: MatchEventDtoSideEnum.unknownDefaultOpenApi,
  )
  final MatchEventDtoSideEnum side;

  /// `GOAL`, `OWN_GOAL`, `PENALTY_GOAL`, `MISSED_PENALTY`, `YELLOW`, `RED` or `SUBSTITUTION`.
  @JsonKey(name: r'type', required: true, includeIfNull: false)
  final String type;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MatchEventDto &&
          other.extraMinute == extraMinute &&
          other.minute == minute &&
          other.playerName == playerName &&
          other.relatedPlayerName == relatedPlayerName &&
          other.side == side &&
          other.type == type;

  @override
  int get hashCode =>
      (extraMinute == null ? 0 : extraMinute.hashCode) +
      minute.hashCode +
      playerName.hashCode +
      (relatedPlayerName == null ? 0 : relatedPlayerName.hashCode) +
      side.hashCode +
      type.hashCode;

  factory MatchEventDto.fromJson(Map<String, dynamic> json) =>
      _$MatchEventDtoFromJson(json);

  Map<String, dynamic> toJson() => _$MatchEventDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum MatchEventDtoSideEnum {
  @JsonValue(r'HOME')
  HOME(r'HOME'),
  @JsonValue(r'AWAY')
  AWAY(r'AWAY'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const MatchEventDtoSideEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
