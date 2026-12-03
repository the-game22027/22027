//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:api_client/src/model/team_standing_dto.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'team_form_dto.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class TeamFormDto {
  /// Returns a new [TeamFormDto] instance.
  TeamFormDto({required this.results, required this.standing});

  /// The last 5 finished matches before kickoff, newest first; a shoot-out is a draw.
  @JsonKey(
    name: r'results',
    required: true,
    includeIfNull: false,
    unknownEnumValue: TeamFormDtoResultsEnum.unknownDefaultOpenApi,
  )
  final List<TeamFormDtoResultsEnum> results;

  @JsonKey(name: r'standing', required: true, includeIfNull: true)
  final TeamStandingDto? standing;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TeamFormDto &&
          other.results == results &&
          other.standing == standing;

  @override
  int get hashCode =>
      results.hashCode + (standing == null ? 0 : standing.hashCode);

  factory TeamFormDto.fromJson(Map<String, dynamic> json) =>
      _$TeamFormDtoFromJson(json);

  Map<String, dynamic> toJson() => _$TeamFormDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum TeamFormDtoResultsEnum {
  @JsonValue(r'W')
  W(r'W'),
  @JsonValue(r'D')
  D(r'D'),
  @JsonValue(r'L')
  L(r'L'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const TeamFormDtoResultsEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
