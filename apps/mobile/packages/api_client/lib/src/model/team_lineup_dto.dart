//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:api_client/src/model/lineup_player_dto.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'team_lineup_dto.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class TeamLineupDto {
  /// Returns a new [TeamLineupDto] instance.
  TeamLineupDto({
    required this.bench,

    required this.formation,

    required this.side,

    required this.starters,

    required this.teamId,
  });

  @JsonKey(name: r'bench', required: true, includeIfNull: false)
  final List<LineupPlayerDto> bench;

  @JsonKey(name: r'formation', required: true, includeIfNull: true)
  final String? formation;

  @JsonKey(
    name: r'side',
    required: true,
    includeIfNull: false,
    unknownEnumValue: TeamLineupDtoSideEnum.unknownDefaultOpenApi,
  )
  final TeamLineupDtoSideEnum side;

  @JsonKey(name: r'starters', required: true, includeIfNull: false)
  final List<LineupPlayerDto> starters;

  @JsonKey(name: r'teamId', required: true, includeIfNull: false)
  final String teamId;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TeamLineupDto &&
          other.bench == bench &&
          other.formation == formation &&
          other.side == side &&
          other.starters == starters &&
          other.teamId == teamId;

  @override
  int get hashCode =>
      bench.hashCode +
      (formation == null ? 0 : formation.hashCode) +
      side.hashCode +
      starters.hashCode +
      teamId.hashCode;

  factory TeamLineupDto.fromJson(Map<String, dynamic> json) =>
      _$TeamLineupDtoFromJson(json);

  Map<String, dynamic> toJson() => _$TeamLineupDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum TeamLineupDtoSideEnum {
  @JsonValue(r'HOME')
  HOME(r'HOME'),
  @JsonValue(r'AWAY')
  AWAY(r'AWAY'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const TeamLineupDtoSideEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
