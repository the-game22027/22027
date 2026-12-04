//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'team_standing_dto.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class TeamStandingDto {
  /// Returns a new [TeamStandingDto] instance.
  TeamStandingDto({
    required this.competitionName,

    required this.playedGames,

    required this.points,

    required this.position,
  });

  @JsonKey(name: r'competitionName', required: true, includeIfNull: false)
  final String competitionName;

  @JsonKey(name: r'playedGames', required: true, includeIfNull: false)
  final num playedGames;

  @JsonKey(name: r'points', required: true, includeIfNull: false)
  final num points;

  @JsonKey(name: r'position', required: true, includeIfNull: false)
  final num position;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TeamStandingDto &&
          other.competitionName == competitionName &&
          other.playedGames == playedGames &&
          other.points == points &&
          other.position == position;

  @override
  int get hashCode =>
      competitionName.hashCode +
      playedGames.hashCode +
      points.hashCode +
      position.hashCode;

  factory TeamStandingDto.fromJson(Map<String, dynamic> json) =>
      _$TeamStandingDtoFromJson(json);

  Map<String, dynamic> toJson() => _$TeamStandingDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
