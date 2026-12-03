//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:api_client/src/model/motm_player_dto.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'man_of_the_match_dto.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ManOfTheMatchDto {
  /// Returns a new [ManOfTheMatchDto] instance.
  ManOfTheMatchDto({
    required this.leaders,

    required this.status,

    required this.winners,
  });

  /// The top three by rating while the match is played.
  @JsonKey(name: r'leaders', required: true, includeIfNull: false)
  final List<MotmPlayerDto> leaders;

  /// ADR-0037: the pick waits for the lineups, is open until kickoff, then locked until the final ratings decide.
  @JsonKey(
    name: r'status',
    required: true,
    includeIfNull: false,
    unknownEnumValue: ManOfTheMatchDtoStatusEnum.unknownDefaultOpenApi,
  )
  final ManOfTheMatchDtoStatusEnum status;

  /// The highest rating at the end; several on a tie.
  @JsonKey(name: r'winners', required: true, includeIfNull: false)
  final List<MotmPlayerDto> winners;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ManOfTheMatchDto &&
          other.leaders == leaders &&
          other.status == status &&
          other.winners == winners;

  @override
  int get hashCode => leaders.hashCode + status.hashCode + winners.hashCode;

  factory ManOfTheMatchDto.fromJson(Map<String, dynamic> json) =>
      _$ManOfTheMatchDtoFromJson(json);

  Map<String, dynamic> toJson() => _$ManOfTheMatchDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

/// ADR-0037: the pick waits for the lineups, is open until kickoff, then locked until the final ratings decide.
enum ManOfTheMatchDtoStatusEnum {
  @JsonValue(r'WAITING_FOR_LINEUPS')
  WAITING_FOR_LINEUPS(r'WAITING_FOR_LINEUPS'),
  @JsonValue(r'OPEN')
  OPEN(r'OPEN'),
  @JsonValue(r'LOCKED')
  LOCKED(r'LOCKED'),
  @JsonValue(r'DECIDED')
  DECIDED(r'DECIDED'),
  @JsonValue(r'NO_RESULT')
  NO_RESULT(r'NO_RESULT'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const ManOfTheMatchDtoStatusEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
