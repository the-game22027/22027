//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'meeting_dto.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class MeetingDto {
  /// Returns a new [MeetingDto] instance.
  MeetingDto({
    required this.awayScore,

    required this.awayTeamName,

    required this.competitionName,

    required this.homeScore,

    required this.homeTeamName,

    required this.kickoffAt,

    required this.winner,
  });

  @JsonKey(name: r'awayScore', required: true, includeIfNull: false)
  final num awayScore;

  @JsonKey(name: r'awayTeamName', required: true, includeIfNull: false)
  final String awayTeamName;

  @JsonKey(name: r'competitionName', required: true, includeIfNull: true)
  final String? competitionName;

  @JsonKey(name: r'homeScore', required: true, includeIfNull: false)
  final num homeScore;

  @JsonKey(name: r'homeTeamName', required: true, includeIfNull: false)
  final String homeTeamName;

  @JsonKey(name: r'kickoffAt', required: true, includeIfNull: false)
  final String kickoffAt;

  /// The winner as seen from this match: `HOME` is this match's home team; null for a draw.
  @JsonKey(
    name: r'winner',
    required: true,
    includeIfNull: true,
    unknownEnumValue: MeetingDtoWinnerEnum.unknownDefaultOpenApi,
  )
  final MeetingDtoWinnerEnum? winner;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MeetingDto &&
          other.awayScore == awayScore &&
          other.awayTeamName == awayTeamName &&
          other.competitionName == competitionName &&
          other.homeScore == homeScore &&
          other.homeTeamName == homeTeamName &&
          other.kickoffAt == kickoffAt &&
          other.winner == winner;

  @override
  int get hashCode =>
      awayScore.hashCode +
      awayTeamName.hashCode +
      (competitionName == null ? 0 : competitionName.hashCode) +
      homeScore.hashCode +
      homeTeamName.hashCode +
      kickoffAt.hashCode +
      (winner == null ? 0 : winner.hashCode);

  factory MeetingDto.fromJson(Map<String, dynamic> json) =>
      _$MeetingDtoFromJson(json);

  Map<String, dynamic> toJson() => _$MeetingDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

/// The winner as seen from this match: `HOME` is this match's home team; null for a draw.
enum MeetingDtoWinnerEnum {
  @JsonValue(r'HOME')
  HOME(r'HOME'),
  @JsonValue(r'AWAY')
  AWAY(r'AWAY'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const MeetingDtoWinnerEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
